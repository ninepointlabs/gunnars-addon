-- Hunter: aspects, tracking, the level 10 pet quest, new trainer spells and reminders.
--
-- What Forever lets an addon read (research/ADDON-SURVEY.md 3.3 and 3.4):
--   * Your auras are hidden in combat. The aspect you have on is read out of
--     combat and kept up to date from your own aspect casts; when a fight starts
--     the addon uses that last known aspect and never guesses.
--   * Tracking (C_Minimap.GetTrackingInfo) has no secret flag.
--   * Quest completion (C_QuestLog.IsQuestFlaggedCompleted) is plain data.
local _, ns = ...
local Spells = ns.Spells

local H = {}
ns.Hunter = H

H.aspect = nil -- last known aspect name, false = none, nil = not read yet

local function cfg() return ns.db.char end

----------------------------------------------------------------------------
-- Aspects
----------------------------------------------------------------------------
-- Your best fighting aspect (Hawk from 10, else Monkey) or nil.
function H.CombatAspect()
    for _, a in ipairs(ns.Data.Aspects) do
        if a.combat and Spells.Known(a.name) then return a.name end
    end
    return nil
end

function H.IsTravelAspect(name)
    for _, a in ipairs(ns.Data.Aspects) do
        if a.name == name then return a.travel == true end
    end
    return false
end

-- Out of combat: read the aspect you have on. Keeps the old value if hidden.
function H.ReadAspect()
    if InCombatLockdown() then return H.aspect end
    local a = Spells.ActiveOf(ns.Data.ASPECT_NAMES)
    if a ~= nil then H.aspect = a end
    return H.aspect
end

-- Your own cast (UNIT_SPELLCAST_SUCCEEDED, player): follow aspect changes in combat.
function H.OnOwnCast(spellID)
    spellID = ns.Readable(spellID)
    if not spellID then return end
    local name = C_Spell and C_Spell.GetSpellName and ns.Readable(C_Spell.GetSpellName(spellID))
    if name and ns.Data.SpellByName[name] and ns.Data.SpellByName[name].kind == "aspect" then
        H.aspect = name
        return name
    end
    return nil
end

----------------------------------------------------------------------------
-- Tracking
----------------------------------------------------------------------------
-- The active tracking's name, false (none) or nil (unreadable).
function H.ActiveTracking()
    if not (C_Minimap and C_Minimap.GetNumTrackingTypes and C_Minimap.GetTrackingInfo) then return nil end
    local ok, n = pcall(C_Minimap.GetNumTrackingTypes)
    n = ok and ns.Readable(n) or nil
    if not n then return nil end
    local hunterTrack = {}
    for _, t in ipairs(ns.Data.Tracking) do hunterTrack[t] = true end
    for i = 1, n do
        local ok2, info = pcall(C_Minimap.GetTrackingInfo, i)
        if ok2 and type(info) == "table" and ns.Readable(info.active) and info.name and hunterTrack[info.name] then
            return info.name
        end
    end
    return false
end

function H.KnownTracking()
    local out = {}
    for _, name in ipairs(ns.Data.Tracking) do
        if Spells.Known(name) then table.insert(out, name) end
    end
    return out
end

-- Left-click tracking (your choice, else the first you know) and right-click (the next one).
function H.TrackingPair()
    local known = H.KnownTracking()
    if #known == 0 then return nil, nil end
    local pref = cfg().hunterBar.tracking
    local left, idx = known[1], 1
    for i, n in ipairs(known) do if n == pref then left, idx = n, i end end
    local right = known[idx + 1] or (idx > 1 and known[1]) or nil
    return left, right
end

----------------------------------------------------------------------------
-- The level 10 pet quest
----------------------------------------------------------------------------
local function questDone(id)
    if not id then return nil end
    if cfg().quests.done[id] then return true end
    if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        local ok, done = pcall(C_QuestLog.IsQuestFlaggedCompleted, id)
        if ok then return ns.Readable(done) and true or false end
    end
    return nil
end
H.QuestDone = questDone

function H.PetQuestChain(race)
    if not race then
        local _, file = UnitRace("player")
        race = file
    end
    return ns.Data.PetQuest[race or ""]
end

-- Next step of the pet quest: { index, total, text, chain } or nil (done, too low, or unknown race).
function H.PetQuestStep(level, race)
    level = level or UnitLevel("player") or 1
    if level < 10 then return nil end
    local chain = H.PetQuestChain(race)
    if not chain then return nil end
    if Spells.Known("Tame Beast") and Spells.Known("Call Pet") then
        local t = chain.training
        if t.id and questDone(t.id) == false then
            return { index = 4, total = 4, chain = chain, text = "Training the Beast: see " .. t.who .. " to learn about pet skills." }
        end
        return nil
    end
    for i, s in ipairs(chain.steps) do
        if s.id == nil or questDone(s.id) ~= true then
            return { index = i, total = #chain.steps + 1, chain = chain,
                text = ("Taming the Beast, step %d of %d: tame a %s with the Taming Rod, then return to %s (%s)."):format(
                    i, #chain.steps, s.beast, chain.giver, chain.where) }
        end
    end
    local t = chain.training
    if t.id and questDone(t.id) == false then
        return { index = #chain.steps + 1, total = #chain.steps + 1, chain = chain, text = "Training the Beast: see " .. t.who .. " to learn about pet skills." }
    end
    return nil
end

----------------------------------------------------------------------------
-- Trainer
----------------------------------------------------------------------------
-- Spells with a rank 1 level in (from, to] that you don't know yet.
function H.NewSpells(from, to)
    local out = {}
    for _, s in ipairs(ns.Data.Spells) do
        if s.level > from and s.level <= to and not Spells.Known(s) then table.insert(out, s) end
    end
    return out
end

-- All spells up to your level that you don't know (Learn screen).
function H.Waiting(level)
    return H.NewSpells(0, level or UnitLevel("player") or 1)
end

-- PLAYER_LEVEL_UP: one chat line (feature "trainer"). Returns the spells listed.
function H.TrainerNote(newLevel)
    if not ns.Features.On("trainer") then return nil end
    local old = cfg().lastLevel or (newLevel - 1)
    cfg().lastLevel = newLevel
    local list = H.NewSpells(math.min(old, newLevel - 1), newLevel)
    if #list == 0 then return list end
    local names = {}
    for _, s in ipairs(list) do table.insert(names, s.name) end
    ns.Print(("Level %d: new at your Hunter trainer: %s."):format(newLevel, table.concat(names, ", ")))
    return list
end

----------------------------------------------------------------------------
-- Ammo and quiver tips for your level (used by the ammo warnings)
----------------------------------------------------------------------------
-- The best vendor ammo tier you can use, and whether yours is below it.
function H.AmmoTier(st, level)
    level = level or UnitLevel("player") or 1
    if not st.needs then return nil end
    local best
    for _, t in ipairs(ns.Data.Ammo) do if t.level <= level then best = t end end
    if not best then return nil end
    local mine = st.ammo and not st.mismatch and ns.Data.AmmoLevel[st.ammo.id]
    if not mine or mine >= best.level then return nil end
    return { tier = best, id = best[st.needs], name = best[st.needs .. "Name"], mineLevel = mine }
end

----------------------------------------------------------------------------
-- Reminders (feature "reminders"): out of combat only.
----------------------------------------------------------------------------
function H.Reminders()
    local out = {}
    if not ns.db or not ns.Features.On("reminders") or not ns.isHunter or InCombatLockdown() then return out end
    local r = cfg().reminders
    local function add(e) table.insert(out, e) end
    if r.aspect then
        local best = H.CombatAspect()
        local cur = H.ReadAspect()
        if best and cur == false then
            add({ id = "noAspect", kind = "warn", icon = Spells.Icon(best), open = { "learn", "Aspects and traps" },
                title = "No Aspect on", detail = best .. " before your next pull." })
        elseif best and cur and H.IsTravelAspect(cur) then
            add({ id = "travelAspect", kind = "info", icon = Spells.Icon(cur), open = { "learn", "Aspects and traps" },
                title = cur .. " is on", detail = "Fine for travel. Switch to " .. best .. " before you pull: one hit dazes you." })
        end
    end
    if r.tracking and #H.KnownTracking() > 0 and H.ActiveTracking() == false then
        add({ id = "noTracking", kind = "info", icon = Spells.Icon("Track Beasts"),
            title = "No tracking on", detail = "Track Beasts or Track Humanoids shows your targets on the minimap." })
    end
    if r.pet and Spells.Known("Call Pet") and not ns.Pet.Has() and not (IsMounted and IsMounted()) then
        add({ id = "petAway", kind = "warn", icon = ns.Pet.ICON, open = { "pet" },
            title = "Your pet isn't out", detail = "Call Pet (or Revive Pet if it died)." })
    end
    if r.quest then
        local step = H.PetQuestStep()
        if step then
            add({ id = "petQuest", kind = "info", icon = Spells.Icon("Tame Beast"), open = { "learn", "Class quests" },
                title = "Pet quest", detail = step.text })
        end
    end
    return out
end

-- A fight starts with a travel aspect on (last known): one chat line per fight.
function H.CombatStartCheck()
    if not ns.Features.On("reminders") or not cfg().reminders.aspect then return nil end
    local cur = H.aspect
    if cur and H.IsTravelAspect(cur) then
        local best = H.CombatAspect()
        ns.Print(("|cffffc14d%s is on in a fight:|r you'll be dazed when hit.%s"):format(cur, best and (" Switch to " .. best .. ".") or ""))
        return cur
    end
    return nil
end
