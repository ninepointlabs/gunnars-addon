-- Learn the Hunter (feature "guides"): simple guides from Data/Hunter.lua.
-- Tabs: Your specs · Pets · Aspects and traps · Weapons and ammo · Spells · Class quests.
local _, ns = ...
local UI = ns.UI
local D = ns.Data

local TABS = { "Your specs", "Pets", "Aspects and traps", "Weapons and ammo", "Spells", "Class quests" }
local tab = TABS[1]

local function sources(L, keys)
    for _, k in ipairs(keys or {}) do
        if D.Sources[k] then L:Source({ source_url = D.Sources[k], checked = D.CHECKED }) end
    end
end

local render = {}

render["Your specs"] = function(L, c)
    L:Text("Three ways to play a Hunter. You pick with your talents from level 10 (one point per level). All three shoot first; they differ in what helps you.", { size = 13 })
    for _, s in ipairs(D.Specs) do
        L:Label(s.name)
        L:Row({ title = s.role, sub = s.best })
        L:Text(table.concat(s.how, " "), { size = 13 })
        L:Text(UI.Hex(UI.C.dim) .. "Key buttons: " .. table.concat(s.buttons, " · ") .. "|r", { size = 12 })
        L:Text(UI.Hex(UI.C.dim) .. "Talents to look at: " .. s.talents .. "|r", { size = 12 })
        sources(L, s.src)
    end
    L:Note("Talents are from Icy Veins' Forever calculator data (5 Dec 2026), which includes the Nov 2 development notes and the 4 Dec hotfix values. Blizzard removed a few leftover talents on 7 Dec; your talent window is the final word.")
end

render["Pets"] = function(L, c)
    for _, g in ipairs(D.PetGuide) do L:Row({ title = g.title, sub = g.text }) end
    L:Label("Pet spells")
    for _, s in ipairs(D.Spells) do
        if s.kind == "pet" then
            local known = ns.Spells.Known(s)
            L:Spell(s.ids[1], s.name, s.text, known and "Known" or ("Level " .. s.level))
        end
    end
    sources(L, D.PetGuideSrc)
    L:Note("Happiness: an unhappy pet does less damage (125% happy, 100% content, 75% unhappy per one guide; not confirmed in game).")
    L:Note("Tame Beast: the Forever tooltip says a 20 second channel; two guides say 10.")
end

render["Aspects and traps"] = function(L, c)
    L:Label("Aspects (one at a time)")
    for _, a in ipairs(D.Aspects) do
        local rec = D.SpellByName[a.name]
        local known = ns.Spells.Known(a.name)
        L:Spell(rec and rec.ids[1], a.name, a.when, known and "Known" or (rec and ("Level " .. rec.level) or ""))
    end
    L:Text(UI.Hex(UI.C.dim) .. "There's no Aspect of the Viper on Forever: drink between fights for mana.|r", { size = 12 })
    L:Label("Stings, traps and more")
    for _, g in ipairs(D.TrapGuide) do L:Row({ title = g.title, sub = g.text }) end
    sources(L, D.TrapGuideSrc)
    L:Note("No Aspect of the Viper: absent from Method's and the Forever wiki's ability lists and from Conquest Capped. The spell is in Wowhead's database, which doesn't prove a trainer teaches it.")
end

render["Weapons and ammo"] = function(L, c)
    L:Label("Weapons by level")
    for _, w in ipairs(D.Weapons) do L:Row({ title = w.when, sub = w.text }) end
    L:Label("Vendor ammo by level")
    for _, t in ipairs(D.Ammo) do
        local mine = c.level >= t.level
        L:Row({ chip = mine and { text = "Yours", kind = "good" } or { text = "Level " .. t.level, kind = "neutral" },
            title = t.arrowName .. " · " .. t.bulletName, sub = ("Level %d, adds %s damage per second. %s."):format(t.level, tostring(t.dps), t.where) })
    end
    L:Label("Quivers and ammo pouches")
    local list = {}
    for id, h in pairs(D.Holders) do if h.kind == "arrow" then table.insert(list, { id = id, h = h }) end end
    table.sort(list, function(a, b) if a.h.slots ~= b.h.slots then return a.h.slots < b.h.slots end return a.id < b.id end)
    for _, e in ipairs(list) do
        L:Item(e.id, e.h.name, ("%d slots, %d%% faster shots · level %d%s"):format(e.h.slots, e.h.haste, e.h.level, e.h.where and (" · " .. e.h.where) or ""))
    end
    L:Text(UI.Hex(UI.C.dim) .. "Every quiver has an ammo pouch twin with the same slots for guns. Only one quiver or pouch bonus counts.|r", { size = 12 })
    sources(L, D.WeaponsSrc)
    sources(L, D.HoldersSrc)
    L:Note("The Classic Dwarf gun racial isn't listed in any Forever source, so the addon shows no gun bonus.")
end

render["Spells"] = function(L, c)
    local waiting = ns.Hunter.Waiting(c.level)
    if #waiting > 0 then
        L:Label("Waiting at your trainer")
        for _, s in ipairs(waiting) do L:Spell(s.ids[1], s.name, s.text, "Level " .. s.level, nil, { chip = { text = "Train", kind = "warn" } }) end
    end
    L:Label("Coming next")
    local n = 0
    for _, s in ipairs(D.Spells) do
        if s.level > c.level and n < 12 then
            n = n + 1
            L:Spell(s.ids[1], s.name, s.text, "Level " .. s.level)
        end
    end
    if n == 0 then L:Text(UI.Hex(UI.C.dim) .. "Nothing new: you have every trainer spell.|r") end
    L:Note("Levels are the rank 1 \"Requires level\" from Wowhead's Forever spell data. Higher ranks come every few levels.")
    sources(L, { "S5", "S6", "S11" })
end

render["Class quests"] = function(L, c)
    local chain = ns.Hunter.PetQuestChain()
    L:Label("The level 10 pet quest")
    if chain then
        local step = ns.Hunter.PetQuestStep(c.level)
        L:Row({ title = ("%s in %s"):format(chain.giver, chain.where),
            sub = step and step.text or (c.level < 10 and "Starts at level 10 from your Hunter trainer." or "Done, or not needed.") })
        for i, s in ipairs(chain.steps) do
            local done = s.id and ns.Hunter.QuestDone(s.id)
            L:Row({ chip = done and { text = "Done", kind = "good" } or { text = "Step " .. i, kind = "neutral" },
                title = "Tame a " .. s.beast, sub = "Use the Taming Rod on it, then return to " .. chain.giver .. "." })
        end
        L:Row({ chip = (chain.training.id and ns.Hunter.QuestDone(chain.training.id)) and { text = "Done", kind = "good" } or { text = "Last", kind = "neutral" },
            title = "Training the Beast", sub = "Visit " .. chain.training.who .. " to learn about pet skills." })
        if chain.unconfirmed then L:Flag("These steps come from guides only; the quest ids aren't confirmed yet.") end
        sources(L, chain.src)
    else
        L:Text("Your race's pet quest isn't in the addon's data yet. Your Hunter trainer gives it at level 10.", { size = 13 })
    end
    L:Label("Later class quests")
    for _, q in ipairs(D.ClassQuests) do
        if q.level > 10 then
            L:Row({ chip = { text = "Level " .. q.level, kind = c.level >= q.level and "info" or "neutral" }, title = q.name, sub = q.text })
            if q.unconfirmed then L:Note(q.name .. ": from one guide only, not confirmed.") end
            sources(L, q.src)
        end
    end
    L:Note("One guide says there's no Hunter class quest between 10 and 50.")
end

UI.RegisterPanel({
    key = "learn", label = "Learn the Hunter",
    enabled = function() return ns.Features.On("guides") end,
    setSub = function(sub) for _, t in ipairs(TABS) do if t == sub then tab = sub end end end,
    render = function(L, c)
        L:Title("Learn the Hunter", "Simple guides for WoW Forever. Plain words, short lists.")
        local items = {}
        for _, t in ipairs(TABS) do
            table.insert(items, { label = t, active = tab == t, onClick = function() tab = t UI.Refresh() end })
        end
        L:Tabs(items)
        render[tab](L, c)
    end,
})
ns.LearnTabs = TABS
