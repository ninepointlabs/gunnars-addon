-- Features: one on/off switch per feature (Settings > Features).
--
-- A feature that is off is really off: Core/Boot.lua registers only the events
-- an enabled feature needs, its frames are hidden, its OnUpdate scripts are
-- cleared, and it adds no warnings, chat lines or reminders. Switching works
-- without /reload. Features that own secure buttons (Feed Pet, the Hunter bar,
-- the consumables bar) can only show or hide out of combat (Blizzard rule): a
-- switch flipped in combat is saved and applied when combat ends.
--
-- Storage: GunnarsAddonCharDB.features[key] = true|false (per character).
-- Defaults: `default` is the value for a new character. `upgrade` is the value
-- for a character that already used v0.1.0, so a v0.1.0 user keeps exactly the
-- screen they had: new features that add frames, sounds or chat lines start
-- off for them (Settings > Features turns them on). See Core/DB.lua.
local _, ns = ...

local F = {}
ns.Features = F

-- Order = the order in Settings > Features.
F.LIST = {
    -- Supplies (v0.1.0)
    { key = "ammo", group = "Supplies", label = "Ammo warnings", since = "0.1.0",
        desc = "Low and almost-out warnings with shots and combat minutes left, wrong ammo for your weapon, the wrong quiver or pouch, and an upgrade in your bags." },
    { key = "restock", group = "Supplies", label = "Restock card at merchants", since = "0.1.0",
        desc = "Next to a merchant's window: the ammo and pet food it sells for you, with a suggested amount and optional Buy buttons." },
    { key = "petCare", group = "Supplies", label = "Pet happiness and food warnings", since = "0.1.0",
        desc = "Warns when your pet is only content or unhappy, losing loyalty or dead, and when its food runs low." },
    { key = "feedButton", group = "Supplies", label = "Feed Pet button", since = "0.1.0", secure = true,
        desc = "A small button: one press, out of combat, feeds your pet the food marked Feed next." },
    { key = "consumables", group = "Supplies", label = "Consumables bar", since = "0.2.0", secure = true, upgrade = false,
        desc = "One button each for food, drink, bandage, healing potion and mana potion: it shows the best one you carry and uses exactly that stack. Also ammo and pet food cells that share the ammo and pet food logic." },
    -- Hunter (v0.2.0)
    { key = "hunterBar", group = "Hunter", label = "Hunter bar", since = "0.2.0", secure = true, upgrade = false,
        desc = "Aspect, Hunter's Mark, pet (call, revive, mend) and tracking buttons. One press is one cast. The buttons only change out of combat." },
    { key = "deadZone", group = "Hunter", label = "Dead zone warning", since = "0.2.0", upgrade = false,
        desc = "A short line over the Auto Shot bar's spot: your enemy target is too close to shoot but too far to hit (step back), in melee range, in range, or too far." },
    { key = "autoShot", group = "Hunter", label = "Auto Shot bar", since = "0.2.0", default = false, upgrade = false,
        desc = "A thin bar that fills between your Auto Shots and marks the half second when moving delays the shot. Off by default: Forever has its own swing timer (Options > Advanced > Swing Timers)." },
    { key = "reminders", group = "Hunter", label = "Reminders", since = "0.2.0", upgrade = false,
        desc = "Out of combat only: no Aspect on, no tracking on, your pet is not out, and your next class quest (the level 10 pet quest)." },
    { key = "trainer", group = "Hunter", label = "Trainer note at level up", since = "0.2.0", upgrade = false,
        desc = "A short chat note when new Hunter spells or pet skills are waiting at your trainer." },
    { key = "guides", group = "Hunter", label = "Learn the Hunter screen", since = "0.2.0",
        desc = "Simple guides: the three specs, pets made simple, aspects, stings and traps, weapons and ammo by level, and class quests." },
    -- Bags (v0.1.0)
    { key = "protection", group = "Bags", label = "Item protection", since = "0.1.0",
        desc = "Ammo, quivers and pouches, pet food and items you lock: ask before deleting, Buy back after a sale, the Protection screen." },
    { key = "tooltips", group = "Bags", label = "\"Protected\" line on item tooltips", since = "0.1.0",
        desc = "A line on the tooltip of every protected item." },
    -- Window (v0.1.0)
    { key = "panel", group = "Window", label = "Needs attention panel", since = "0.1.0",
        desc = "The small on-screen list of what needs your attention. Click it to open the window." },
    { key = "minimap", group = "Window", label = "Minimap button", since = "0.1.0",
        desc = "Opens the window. /gunnar always works." },
}
F.BY_KEY = {}
for _, d in ipairs(F.LIST) do F.BY_KEY[d.key] = d end

F.pending = {} -- key -> value waiting for combat to end

local function store()
    return ns.db and ns.db.char and ns.db.char.features
end

-- Is the feature on? Unknown keys are an error (tests catch typos).
function F.On(key)
    assert(F.BY_KEY[key], "unknown feature " .. tostring(key))
    local s = store()
    if not s then return false end
    return s[key] == true
end

-- Defaults. upgraded = true: values for a character that used v0.1.0.
function F.Defaults(upgraded)
    local t = {}
    for _, d in ipairs(F.LIST) do
        if upgraded and d.upgrade ~= nil then t[d.key] = d.upgrade
        else t[d.key] = d.default ~= false end
    end
    return t
end

-- Turn a feature on or off. Returns "applied" or "after combat".
function F.Set(key, on)
    assert(F.BY_KEY[key], "unknown feature " .. tostring(key))
    on = on and true or false
    local def = F.BY_KEY[key]
    if def.secure and InCombatLockdown() then
        F.pending[key] = on
        ns.Print(def.label .. ": " .. (on and "on" or "off") .. " after combat (Blizzard only lets buttons change out of combat).")
        return "after combat"
    end
    F.pending[key] = nil
    store()[key] = on
    ns.Fire("FEATURE_CHANGED", key, on)
    return "applied"
end

-- Flipped in combat: apply now (PLAYER_REGEN_ENABLED).
function F.ApplyPending()
    for key, on in pairs(F.pending) do
        F.pending[key] = nil
        store()[key] = on
        ns.Fire("FEATURE_CHANGED", key, on)
    end
end

-- The value Settings should show (the pending one, if any).
function F.Shown(key)
    if F.pending[key] ~= nil then return F.pending[key] end
    return F.On(key)
end

function F.AnyOn(...)
    for i = 1, select("#", ...) do
        if F.On(select(i, ...)) then return true end
    end
    return false
end

function F.SetAll(on)
    for _, d in ipairs(F.LIST) do F.Set(d.key, on) end
end
