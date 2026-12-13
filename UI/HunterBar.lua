-- Hunter bar (feature "hunterBar"): Aspect, Hunter's Mark, pet and tracking buttons.
--
-- Each button is a secure macro of the addon's own: one press is one cast.
-- What a button casts is set out of combat from the spells you know and
-- stays fixed in combat. The pet button picks with macro conditions, which
-- the game checks at the moment you press it (no addon logic in combat):
--   /cast [@pet,dead] Revive Pet; [nopet] Call Pet; Mend Pet
local _, ns = ...
local UI = ns.UI
local Spells = ns.Spells

local HB = {}
ns.HunterBar = HB

HB.bar = UI.SecureBar.New({
    name = "GunnarsHunterBar",
    cfg = function() return ns.db.char.hunterBar end,
    defaultPoint = { "BOTTOM", 0, 190 },
    afterClick = function() pcall(HB.Refresh) end,
})
local pending = false

local function known(name) return Spells.Known(name) and name or nil end

-- Pure: the cells the bar should show now (tests read it).
function HB.Specs()
    local out = {}
    if not ns.Features.On("hunterBar") or not ns.isHunter then return out end
    local show = ns.db.char.hunterBar.show
    if show.aspect then
        local best = ns.Hunter.CombatAspect()
        if best then
            local cheetah = known("Aspect of the Cheetah")
            local monkey = best ~= "Aspect of the Monkey" and known("Aspect of the Monkey") or nil
            local cur = ns.Hunter.aspect
            local lines = { "Left-click: " .. best }
            if cheetah then table.insert(lines, "Right-click: " .. cheetah) end
            if monkey then table.insert(lines, "Middle-click: " .. monkey) end
            if cur ~= nil then table.insert(lines, "On now: " .. (cur or "no aspect")) end
            table.insert(out, { key = "aspect", icon = Spells.Icon(best), tipTitle = "Aspect", tipLines = lines,
                tint = (cur == false or (cur and ns.Hunter.IsTravelAspect(cur))) and UI.C.warn or nil,
                macros = { ["1"] = "/cast " .. best, ["2"] = cheetah and ("/cast " .. cheetah) or nil, ["3"] = monkey and ("/cast " .. monkey) or nil } })
        end
    end
    if show.mark and known("Hunter's Mark") then
        table.insert(out, { key = "mark", icon = Spells.Icon("Hunter's Mark"), tipTitle = "Hunter's Mark",
            tipLines = { "Marks your enemy target. Everyone's ranged attacks hit it harder." },
            macros = { [""] = "/cast [@target,harm,nodead] Hunter's Mark" } })
    end
    if show.pet and known("Call Pet") then
        local parts, lines = {}, {}
        if known("Revive Pet") then table.insert(parts, "[@pet,dead] Revive Pet") table.insert(lines, "Pet dead: Revive Pet") end
        table.insert(parts, "[nopet] Call Pet")
        table.insert(lines, "No pet out: Call Pet")
        if known("Mend Pet") then table.insert(parts, "Mend Pet") table.insert(lines, "Pet out: Mend Pet") end
        local pt = ns.Pet.State()
        table.insert(out, { key = "pet", icon = ns.Pet.ICON, tipTitle = "Pet", tipLines = lines,
            tint = (not pt.has or pt.dead) and UI.C.warn or nil,
            macros = { [""] = "/cast " .. table.concat(parts, "; ") } })
    end
    if show.tracking then
        local left, right = ns.Hunter.TrackingPair()
        if left then
            local lines = { "Left-click: " .. left }
            if right then table.insert(lines, "Right-click: " .. right) end
            local active = ns.Hunter.ActiveTracking()
            if active ~= nil then table.insert(lines, "On now: " .. (active or "none")) end
            table.insert(out, { key = "tracking", icon = Spells.Icon(left), tipTitle = "Tracking", tipLines = lines,
                tint = active == false and UI.C.warn or nil,
                macros = { ["1"] = "/cast " .. left, ["2"] = right and ("/cast " .. right) or nil } })
        end
    end
    return out
end

-- Rebuild out of combat; in combat wait for PLAYER_REGEN_ENABLED.
function HB.Refresh()
    if not ns.db then return end
    if InCombatLockdown() then pending = true return end
    pending = false
    if not ns.Features.On("hunterBar") then
        if HB.bar.holder then HB.bar:Clear() end -- off: never built, or emptied
        return
    end
    HB.bar:Apply(HB.Specs())
end

function HB.AfterCombat()
    if pending then HB.Refresh() end
end

function HB.Shown() return HB.bar:Shown() end
