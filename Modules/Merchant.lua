-- Merchant: which ammo and pet food this vendor sells, and how much to buy.
-- Buying happens only from your click on a Buy button (one click = one purchase).
local _, ns = ...
local Items = ns.Items

local Merchant = {}
ns.Merchant = Merchant

Merchant.open = false

-- Everything relevant the merchant sells:
-- { index, id, name, link, price, stackCount, unitPrice, numAvailable, kind = "arrow"|"bullet"|"food" }
function Merchant.Scan()
    local out = {}
    if not GetMerchantNumItems then return out end
    for i = 1, GetMerchantNumItems() or 0 do
        local id = GetMerchantItemID(i)
        local info = id and C_MerchantFrame.GetItemInfo(i)
        if info and not info.hasExtendedCost and (info.price or 0) > 0 then
            local kind = Items.AmmoKind(id)
            if not kind and ns.Pet.Has() and C_PetInfo.CanPetEatItem(id) then kind = "food" end
            if kind then
                local stackCount = math.max(1, info.stackCount or 1)
                table.insert(out, {
                    index = i, id = id, name = info.name or ("item " .. id), link = GetMerchantItemLink(i),
                    price = info.price, stackCount = stackCount, unitPrice = info.price / stackCount,
                    numAvailable = info.numAvailable or -1, kind = kind, usable = info.isUsable,
                })
            end
        end
    end
    return out
end

-- Round a wanted count up to whole merchant bundles (arrows often come 200 per purchase).
local function bundle(qty, stackCount)
    if qty <= 0 then return 0 end
    return math.ceil(qty / stackCount) * stackCount
end

-- Required level of an ammo item: the researched tier (Data/Hunter.lua), else the item's own level.
function Merchant.AmmoLevel(id)
    local lvl = ns.Data.AmmoLevel[id]
    if lvl then return lvl end
    local info = Items.Info(id)
    return info and info.minLevel or 1
end

-- Suggestions: { ammo = { item, qty, cost, have, target }, food = {...} }
-- Ammo: the best tier you can use at your level; then the ammo you already
-- shoot; then the cheapest per shot. Ammo above your level is left out.
-- Pet food: the cheapest per item.
function Merchant.Suggest(list, ammo, pet)
    list = list or Merchant.Scan()
    ammo = ammo or ns.Ammo.State()
    local out = { ammoItems = {}, foodItems = {} }
    local level = UnitLevel("player") or 1
    for _, it in ipairs(list) do
        if it.kind == "food" then table.insert(out.foodItems, it)
        elseif ammo.needs and it.kind == ammo.needs then
            it.reqLevel = Merchant.AmmoLevel(it.id)
            if it.reqLevel <= level then table.insert(out.ammoItems, it) end
        end
    end
    local function better(a, b, prefer)
        if (a.reqLevel or 0) ~= (b.reqLevel or 0) then return (a.reqLevel or 0) > (b.reqLevel or 0) end
        if prefer and (a.id == prefer) ~= (b.id == prefer) then return a.id == prefer end
        return a.unitPrice < b.unitPrice
    end
    table.sort(out.ammoItems, function(a, b) return better(a, b, ammo.ammo and not ammo.mismatch and ammo.ammo.id) end)
    table.sort(out.foodItems, function(a, b) return better(a, b) end)

    local a = out.ammoItems[1]
    if a then
        local want = ns.Ammo.FillTarget(ammo)
        local qty = bundle(want, a.stackCount)
        if a.numAvailable and a.numAvailable >= 0 then qty = math.min(qty, a.numAvailable * a.stackCount) end
        out.ammo = { item = a, qty = qty, cost = qty * a.unitPrice, have = ammo.bag[ammo.needs] or 0, target = ammo.capacity or (ammo.stack * 4) }
    end
    local f = out.foodItems[1]
    if f then
        pet = pet or ns.Pet.State()
        local target = ns.db.char.merchant.foodTarget
        local want = math.max(0, target - (pet.foodCount or 0))
        local qty = bundle(want, f.stackCount)
        if f.numAvailable and f.numAvailable >= 0 then qty = math.min(qty, f.numAvailable * f.stackCount) end
        out.food = { item = f, qty = qty, cost = qty * f.unitPrice, have = pet.foodCount or 0, target = target }
    end
    return out
end

-- Buy `qty` items of merchant slot `index`, split by the merchant's max stack.
-- Call only from a click. Returns how many were requested (0 if not affordable).
function Merchant.Buy(index, qty)
    if not Merchant.open or not qty or qty <= 0 then return 0 end
    local info = C_MerchantFrame.GetItemInfo(index)
    if not info or info.hasExtendedCost then return 0 end
    local unit = (info.price or 0) / math.max(1, info.stackCount or 1)
    if unit * qty > GetMoney() then
        ns.Print(("Not enough money: %s needed."):format(Items.Money(unit * qty)))
        return 0
    end
    local maxStack = math.max(1, GetMerchantItemMaxStack(index) or 1)
    local left = qty
    while left > 0 do
        local n = math.min(left, maxStack)
        BuyMerchantItem(index, n)
        left = left - n
    end
    return qty
end
