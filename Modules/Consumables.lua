-- Consumables: the best food, drink, bandage, healing and mana potion in your bags.
--
-- Shares the bag scan (Items.EachSlot) and the "Well Fed" check (Pet.IsBuffFood)
-- with the pet food helper, so buff food is kept out of the plain food button
-- exactly as it's kept back from your pet. Ammo and pet food cells on the bar
-- use Ammo.State and Pet.State directly (no second copy of that logic).
--
-- How an item's kind is found: the known vendor ids in Data/Hunter.lua first,
-- then the item class (consumable: potion 1, food and drink 5, bandage 7) and
-- the tooltip ("while eating", "while drinking", "health", "mana"). Amounts
-- are read from the tooltip because Forever changed them (research/NOTES.md 11).
-- An item whose tooltip has a red "Requires" line can't be used and is skipped.
local _, ns = ...
local Items = ns.Items

local Cons = {}
ns.Consumables = Cons

Cons.KINDS = { "food", "drink", "bandage", "health", "mana" }
Cons.LABEL = { food = "Food", drink = "Drink", bandage = "Bandage", health = "Healing potion", mana = "Mana potion" }
Cons.ICON = {
    food = "Interface\\Icons\\INV_Misc_Food_15", drink = "Interface\\Icons\\INV_Drink_07",
    bandage = "Interface\\Icons\\INV_Misc_Bandage_15", health = "Interface\\Icons\\INV_Potion_51",
    mana = "Interface\\Icons\\INV_Potion_72",
}
Cons.SUB_POTION, Cons.SUB_BANDAGE = 1, 7

local KNOWN = {}
for kind, list in pairs(ns.Data.Consumables) do
    for id, lvl in pairs(list) do KNOWN[id] = { kind = kind, req = lvl } end
end
Cons.KNOWN = KNOWN

local function lines(bag, slot)
    if not (C_TooltipInfo and C_TooltipInfo.GetBagItem) then return {} end
    local data = C_TooltipInfo.GetBagItem(bag, slot)
    local out = {}
    for _, line in ipairs(data and data.lines or {}) do
        local text = ns.Readable(line.leftText)
        if text then table.insert(out, { text = text, color = line.leftColor }) end
    end
    return out
end

local function isRed(c)
    if type(c) ~= "table" then return false end
    local r, g, b = c.r or c[1], c.g or c[2], c.b or c[3]
    return r and g and b and r > 0.9 and g < 0.3 and b < 0.3 or false
end

-- What one bag slot is: { kind, amount, req, usable } or nil.
function Cons.Classify(bag, slot, info)
    local id = info.itemID
    if ns.Data.ConsumableSkip[id] then return nil end
    local t = Items.Instant(id)
    if not t or t.classID ~= Items.CLASS_CONSUMABLE then return nil end
    local known = KNOWN[id]
    local tip = lines(bag, slot)
    local text, usable = {}, true
    for _, l in ipairs(tip) do
        table.insert(text, l.text:lower())
        if l.text:find("^Requires") and isRed(l.color) then usable = false end
    end
    local all = table.concat(text, "\n")
    local kind = known and known.kind
    if not kind then
        if t.subclassID == Cons.SUB_BANDAGE then kind = "bandage"
        elseif t.subclassID == Items.SUB_FOOD then
            if all:find("while drinking", 1, true) then kind = "drink"
            elseif all:find("while eating", 1, true) then kind = "food" end
        elseif t.subclassID == Cons.SUB_POTION then
            if all:find("restores %d+ to %d+ health") then kind = "health"
            elseif all:find("restores %d+ to %d+ mana") then kind = "mana" end
        end
    end
    if not kind then return nil end
    if kind == "food" and ns.Pet.IsBuffFood(bag, slot) then return nil end -- buff food: kept for when you want the buff
    if kind == "food" and all:find("while drinking", 1, true) and not known then kind = "drink" end
    local amount = tonumber(all:match("restores (%d+)")) or tonumber(all:match("heals (%d+)")) or 0
    local info2 = Items.Info(id)
    return { kind = kind, amount = amount, req = known and known.req or (info2 and info2.minLevel) or 1, usable = usable }
end

-- Higher tier first, then bigger amount, then the smaller stack (use it up), then bag order.
function Cons.Better(a, b)
    if a.req ~= b.req then return a.req > b.req end
    if a.amount ~= b.amount then return a.amount > b.amount end
    if a.count ~= b.count then return a.count < b.count end
    return a.bag * 100 + a.slot < b.bag * 100 + b.slot
end

-- { food = { best, count, list }, ... } for everything you can use now.
function Cons.Scan(level)
    level = level or UnitLevel("player") or 1
    local out = {}
    for _, k in ipairs(Cons.KINDS) do out[k] = { list = {}, count = 0 } end
    Items.EachSlot(function(bag, slot, info)
        local c = Cons.Classify(bag, slot, info)
        if c and c.usable and (c.kind == "bandage" or c.req <= level) then
            local it = Items.Info(info.itemID)
            local e = { bag = bag, slot = slot, id = info.itemID, count = info.stackCount or 1, amount = c.amount, req = c.req,
                name = it and it.name, icon = it and it.icon }
            local k = out[c.kind]
            table.insert(k.list, e)
            k.count = k.count + e.count
        end
    end)
    for _, k in ipairs(Cons.KINDS) do
        table.sort(out[k].list, Cons.Better)
        out[k].best = out[k].list[1]
    end
    return out
end

function Cons.UseMacro(e)
    return e and ("/use %d %d"):format(e.bag, e.slot) or nil
end
