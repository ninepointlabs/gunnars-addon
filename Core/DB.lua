-- SavedVariables.
--
-- GunnarsAddonDB      (account)        minimap angle, debug, what's new seen
-- GunnarsAddonCharDB  (per character)  feature switches, thresholds, ammo usage
--                                       history, protection, frame positions,
--                                       merchant/feed/bar options, class quests
--
-- Schema 1 = v0.1.0. Schema 2 = v0.2.0: one switch per feature in
-- char.features (see Core/Features.lua and DB.Migrate below).
local _, ns = ...

local DB = {}
ns.DB = DB

DB.SCHEMA = 2

local function deepDefaults(target, defaults)
    for k, v in pairs(defaults) do
        if type(v) == "table" then
            if type(target[k]) ~= "table" then target[k] = {} end
            deepDefaults(target[k], v)
        elseif target[k] == nil then
            target[k] = v
        end
    end
    return target
end
DB.deepDefaults = deepDefaults

DB.accountDefaults = {
    schema = DB.SCHEMA,
    minimap = { angle = 200, hide = false },
    tooltip = { enabled = true }, -- v0.1.0 switch; read once per character by DB.Migrate
    debug = false,
    seenVersion = nil,            -- last version whose "What's new" chat line was shown
}

DB.charDefaults = {
    schema = DB.SCHEMA,
    features = {},            -- filled from Features.Defaults() in DB.Init
    ammo = {
        lowShots = 400,       -- "low ammo" at or below this many shots
        criticalShots = 100,  -- "almost out" at or below this many
        lowMinutes = 10,      -- also "low" when the estimate drops under this many combat minutes
        mismatch = true,      -- warn when the ammo doesn't fit the ranged weapon
        fights = {},          -- recent fights: { shots = n, secs = s } (newest last)
    },
    pet = {
        lowFood = 10,         -- "low food" at or below this many pet-edible items
        keepBuffFood = true,  -- feed buff food ("Well Fed") last
        keepCookingMeat = false, -- feed raw meat/fish (cooking ingredients) last
        feedKey = nil,
    },
    merchant = {
        oneClick = false,     -- show the Buy buttons (one click = one purchase)
        foodTarget = 20,      -- suggested pet-food stock
    },
    protect = {
        ammo = true, quiver = true, petFood = true,
        sellGuard = true, deleteGuard = true,
        ignoreQuiverInCleanUp = false, -- opt-in: sets Blizzard's "Ignore this bag" on the quiver's bag
        items = {},           -- itemID -> true: protected by hand (/gunnar protect)
    },
    panel = { onlyWhenNeeded = false, point = nil, locked = false },
    window = { tab = "home" },
    feedBar = { point = nil },
    hunterBar = {
        point = nil, locked = false, scale = 1, vertical = false,
        show = { aspect = true, mark = true, pet = true, tracking = true },
        tracking = nil,       -- preferred tracking spell name (left click); nil = suggested
    },
    consumables = {
        point = nil, locked = false, scale = 1, vertical = false,
        show = { food = true, drink = true, bandage = true, health = true, mana = true, ammo = true, petFood = true },
    },
    autoShot = { point = nil, locked = false, speeds = {} }, -- speeds[weaponID] = learned seconds
    reminders = { aspect = true, tracking = true, pet = true, quest = true },
    quests = { done = {} },   -- questKey -> true (marked done by hand or seen turned in)
    lastLevel = nil,
}

-- v0.1.0 -> v0.2.0: the old per-feature toggles become feature switches.
-- Runs on the raw saved tables before defaults are filled, so a value that was
-- never saved stays at its v0.1.0 default (on). All data (usage history, locked
-- items, thresholds, positions) is kept as it is.
function DB.Migrate(account, char)
    if (char.schema or 1) >= 2 then return false end
    local function on(v) return v ~= false end
    local function t(tab, k) return type(tab[k]) == "table" and tab[k] or {} end
    local f = type(char.features) == "table" and char.features or {}
    for k, v in pairs(ns.Features.Defaults(true)) do
        if f[k] == nil then f[k] = v end
    end
    f.ammo = on(t(char, "ammo").warn)
    f.petCare = on(t(char, "pet").warn)
    f.feedButton = on(t(char, "pet").feedButton)
    f.restock = on(t(char, "merchant").nudge)
    f.panel = on(t(char, "panel").enabled)
    f.tooltips = on(t(account, "tooltip").enabled)
    f.minimap = not t(account, "minimap").hide
    char.features = f
    -- The old switches now live in features; drop them so nothing reads stale values.
    if type(char.ammo) == "table" then char.ammo.warn = nil end
    if type(char.pet) == "table" then char.pet.warn, char.pet.feedButton = nil, nil end
    if type(char.merchant) == "table" then char.merchant.nudge = nil end
    if type(char.panel) == "table" then char.panel.enabled = nil end
    char.schema = 2
    char.upgradedFrom = "0.1.0"
    return true
end

-- Wire up (or create) the saved tables. Pure function of its inputs so tests can
-- drive it without a client.
function DB.Init(account, char)
    account, char = account or {}, char or {}
    local fresh = next(char) == nil
    if not fresh then DB.Migrate(account, char) end
    account = deepDefaults(account, DB.accountDefaults)
    char = deepDefaults(char, DB.charDefaults)
    if fresh then
        -- A new character follows the account's minimap and tooltip choice.
        char.features.minimap = not account.minimap.hide
        char.features.tooltips = account.tooltip.enabled ~= false
    end
    deepDefaults(char.features, ns.Features.Defaults(false))
    char.schema = DB.SCHEMA
    DB.global, DB.char = account, char
    ns.db = { global = account, char = char }
    return account, char
end
