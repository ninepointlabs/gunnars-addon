-- SavedVariables.
--
-- GunnarsAddonDB      (account)        minimap, debug, tooltip line
-- GunnarsAddonCharDB  (per character)  thresholds, ammo usage history, protection,
--                                       panel position, merchant/feed options
local _, ns = ...

local DB = {}
ns.DB = DB

DB.SCHEMA = 1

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
    tooltip = { enabled = true },
    debug = false,
}

DB.charDefaults = {
    schema = DB.SCHEMA,
    ammo = {
        warn = true,
        lowShots = 400,       -- "low ammo" at or below this many shots
        criticalShots = 100,  -- "almost out" at or below this many
        lowMinutes = 10,      -- also "low" when the estimate drops under this many combat minutes
        mismatch = true,      -- warn when the ammo doesn't fit the ranged weapon
        fights = {},          -- recent fights: { shots = n, secs = s } (newest last)
    },
    pet = {
        warn = true,
        lowFood = 10,         -- "low food" at or below this many pet-edible items
        keepBuffFood = true,  -- feed buff food ("Well Fed") last
        keepCookingMeat = false, -- feed raw meat/fish (cooking ingredients) last
        feedButton = true,
        feedKey = nil,
    },
    merchant = {
        nudge = true,
        oneClick = false,     -- show the Buy buttons (one click = one purchase)
        foodTarget = 20,      -- suggested pet-food stock
    },
    protect = {
        ammo = true, quiver = true, petFood = true,
        sellGuard = true, deleteGuard = true,
        ignoreQuiverInCleanUp = false, -- opt-in: sets Blizzard's "Ignore this bag" on the quiver's bag
        items = {},           -- itemID -> true: protected by hand (/gunnar protect)
    },
    panel = { enabled = true, onlyWhenNeeded = false, point = nil, locked = false },
    window = { tab = "home" },
    feedBar = { point = nil },
}

-- Wire up (or create) the saved tables. Pure function of its inputs so tests can
-- drive it without a client.
function DB.Init(account, char)
    account = deepDefaults(account or {}, DB.accountDefaults)
    char = deepDefaults(char or {}, DB.charDefaults)
    DB.global, DB.char = account, char
    ns.db = { global = account, char = char }
    return account, char
end
