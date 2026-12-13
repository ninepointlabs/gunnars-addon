-- Item and bag helpers: item classes, ammo/weapon kinds, bag scans, equipped quivers.
-- See docs/API-CHECK.md for where each call comes from.
local _, ns = ...

local Items = {}
ns.Items = Items

Items.INVSLOT_AMMO = 0     -- INVSLOT_AMMO in Blizzard's Forever constants
Items.INVSLOT_RANGED = 18  -- INVSLOT_RANGED

Items.CLASS_CONSUMABLE = 0
Items.CLASS_WEAPON = 2
Items.CLASS_PROJECTILE = 6
Items.CLASS_TRADEGOODS = 7
Items.CLASS_QUIVER = 11
Items.SUB_FOOD = 5          -- Enum.ItemConsumableSubclass.Fooddrink

-- Projectile subclasses (classic ids; Forever's API docs list no enum, see API-CHECK gap 6).
Items.SUB_ARROW, Items.SUB_BULLET = 2, 3
-- Quiver subclasses (Enum.ItemQuiverSubclass).
Items.SUB_QUIVER, Items.SUB_POUCH = 2, 3

-- Ranged weapon subclass (Enum.ItemWeaponSubclass) -> what it is, what it shoots.
Items.WEAPONS = {
    [2] = { kind = "bow", label = "bow", ammo = "arrow" },
    [18] = { kind = "crossbow", label = "crossbow", ammo = "arrow" },
    [3] = { kind = "gun", label = "gun", ammo = "bullet" },
    [16] = { kind = "thrown", label = "thrown weapon" },
    [19] = { kind = "wand", label = "wand" },
}
Items.AMMO_LABEL = { arrow = "arrows", bullet = "bullets" }
Items.HOLDER = { arrow = "quiver", bullet = "ammo pouch" }

local function instant(id)
    if not id or not (C_Item and C_Item.GetItemInfoInstant) then return nil end
    local itemID, _, subType, equipLoc, icon, classID, subclassID = C_Item.GetItemInfoInstant(id)
    if not itemID then return nil end
    return { id = itemID, subType = subType, equipLoc = equipLoc, icon = icon, classID = classID, subclassID = subclassID }
end
Items.Instant = instant

-- Name, link, quality, level, stack size and vendor price (may be nil until cached).
function Items.Info(id)
    local t = instant(id)
    if not t then return nil end
    local name, link, quality, ilvl, minLevel, _, _, stack, _, _, sellPrice = C_Item.GetItemInfo(id)
    t.name = name or (C_Item.GetItemNameByID and C_Item.GetItemNameByID(t.id)) or ("item " .. t.id)
    t.link, t.quality, t.ilvl, t.minLevel = link, quality, ilvl, minLevel
    t.stack = stack
    t.sellPrice = sellPrice or 0
    return t
end

-- Localized projectile subclass names, for the fallback when the id doesn't match.
local subNames
local function projectileSubName(sub)
    if subNames == nil then
        subNames = {}
        if C_Item.GetItemSubClassInfo then
            subNames.arrow = C_Item.GetItemSubClassInfo(Items.CLASS_PROJECTILE, Items.SUB_ARROW)
            subNames.bullet = C_Item.GetItemSubClassInfo(Items.CLASS_PROJECTILE, Items.SUB_BULLET)
        end
    end
    if sub and sub == subNames.arrow then return "arrow" end
    if sub and sub == subNames.bullet then return "bullet" end
    return nil
end

-- "arrow" | "bullet" | nil (not ammo).
function Items.AmmoKind(id)
    local t = type(id) == "table" and id or instant(id)
    if not t or t.classID ~= Items.CLASS_PROJECTILE then return nil end
    if t.subclassID == Items.SUB_ARROW then return "arrow" end
    if t.subclassID == Items.SUB_BULLET then return "bullet" end
    return projectileSubName(t.subType)
end

-- The ranged weapon entry from Items.WEAPONS, or nil.
function Items.WeaponKind(id)
    local t = type(id) == "table" and id or instant(id)
    if not t or t.classID ~= Items.CLASS_WEAPON then return nil end
    return Items.WEAPONS[t.subclassID]
end

-- "arrow" (quiver) | "bullet" (ammo pouch) | nil (not a quiver/pouch).
function Items.HolderKind(id)
    local t = type(id) == "table" and id or instant(id)
    if not t or t.classID ~= Items.CLASS_QUIVER then return nil end
    if t.subclassID == Items.SUB_QUIVER then return "arrow" end
    if t.subclassID == Items.SUB_POUCH then return "bullet" end
    return nil
end

function Items.IsPlayerFood(id)
    local t = type(id) == "table" and id or instant(id)
    return t and t.classID == Items.CLASS_CONSUMABLE and t.subclassID == Items.SUB_FOOD or false
end

function Items.NumBags()
    return NUM_BAG_SLOTS or 4
end

-- fn(bag, slot, info) for every filled slot in the backpack and bags 1-4.
-- info = C_Container.GetContainerItemInfo (stackCount, itemID, hyperlink, ...).
function Items.EachSlot(fn)
    for bag = 0, Items.NumBags() do
        local n = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, n do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then fn(bag, slot, info) end
        end
    end
end

-- The item equipped in bag slot `bag` (1-4), or nil.
function Items.BagItemID(bag)
    if bag == 0 or not C_Container.ContainerIDToInventoryID then return nil end
    local inv = C_Container.ContainerIDToInventoryID(bag)
    return inv and GetInventoryItemID("player", inv) or nil
end

-- Equipped quivers and ammo pouches: { bag, id, kind ("arrow"|"bullet"), slots, name }.
function Items.EquippedHolders()
    local out = {}
    for bag = 1, Items.NumBags() do
        local id = Items.BagItemID(bag)
        local kind = id and Items.HolderKind(id)
        if kind then
            local info = Items.Info(id)
            table.insert(out, { bag = bag, id = id, kind = kind, slots = C_Container.GetContainerNumSlots(bag) or 0, name = info and info.name })
        end
    end
    return out
end

-- Slot count of a quiver/pouch that sits in your bags (not equipped): from the
-- researched table (Data/Hunter.lua) first, then the tooltip's "<n> Slot" line.
function Items.HolderSlots(bag, slot, id)
    local rec = id and ns.Data.Holders[id]
    if rec then return rec.slots end
    return Items.HolderSlotsFromTooltip(bag, slot)
end

-- The container slot count isn't readable until it's equipped, so this reads the
-- tooltip's "<n> Slot Quiver" line; nil when unknown.
function Items.HolderSlotsFromTooltip(bag, slot)
    if not (C_TooltipInfo and C_TooltipInfo.GetBagItem) then return nil end
    local data = C_TooltipInfo.GetBagItem(bag, slot)
    for _, line in ipairs(data and data.lines or {}) do
        local text = ns.Readable(line.leftText)
        local n = text and tonumber(text:match("^(%d+) Slot"))
        if n then return n end
    end
    return nil
end

function Items.Money(copper)
    copper = math.floor(copper or 0)
    local g, s, c = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
    local parts = {}
    if g > 0 then table.insert(parts, g .. "g") end
    if s > 0 then table.insert(parts, s .. "s") end
    if c > 0 or #parts == 0 then table.insert(parts, c .. "c") end
    return table.concat(parts, " ")
end
