-- Pet: happiness, diet, the food in your bags, and which one to feed.
--
-- Forever gives 3 happiness levels (1 Unhappy, 2 Content, 3 Happy), the damage
-- percentage and the loyalty trend (C_PetInfo.GetPetHappiness), the diet, and
-- C_PetInfo.CanPetEatItem. There's no "minutes until unhappy". See API-CHECK gap 2.
local _, ns = ...
local Items = ns.Items

local Pet = {}
ns.Pet = Pet

Pet.FEED_SPELL = 6991 -- Feed Pet (FEED_PET_SPELL_ID in Blizzard's Forever UI)
Pet.HAPPINESS = { [1] = "Unhappy", [2] = "Content", [3] = "Happy" }
Pet.ICON = "Interface\\Icons\\Ability_Hunter_BeastTraining"

local function cfg() return ns.db.char.pet end

function Pet.Has()
    local hasUI, isHunterPet = false, false
    if HasPetUI then hasUI, isHunterPet = HasPetUI() end
    return (hasUI and isHunterPet) and UnitExists("pet") and true or false
end

-- Food tiers (lower = feed first):
--   1  useless to you (the pet eats it, you can't)
--   2  plain food you could eat
--   3  raw meat/fish kept for Cooking (only with "keep cooking ingredients")
--   4  buff food ("Well Fed"; only with "keep buff food")
Pet.TIER_TEXT = {
    [1] = "you can't eat it",
    [2] = "plain food",
    [3] = "cooking ingredient, kept for you",
    [4] = "buff food, kept for you",
}

local function isBuffFood(bag, slot)
    if not (C_TooltipInfo and C_TooltipInfo.GetBagItem) then return false end
    local data = C_TooltipInfo.GetBagItem(bag, slot)
    for _, line in ipairs(data and data.lines or {}) do
        local text = ns.Readable(line.leftText)
        if text and text:lower():find("well fed", 1, true) then return true end
    end
    return false
end

Pet.IsBuffFood = isBuffFood -- shared with Modules/Consumables.lua

function Pet.Tier(info, bag, slot)
    local c = cfg()
    if c.keepBuffFood and Items.IsPlayerFood(info) and isBuffFood(bag, slot) then return 4 end
    if Items.IsPlayerFood(info) then return 2 end
    if c.keepCookingMeat and info.classID == Items.CLASS_TRADEGOODS then return 3 end
    return 1
end

local function canEat(id)
    if not (C_PetInfo and C_PetInfo.CanPetEatItem) then return false end
    return ns.Readable(C_PetInfo.CanPetEatItem(id)) and true or false
end

-- Pet-edible food in your bags, best to feed first.
function Pet.Foods()
    local list, total = {}, 0
    Items.EachSlot(function(bag, slot, info)
        if canEat(info.itemID) then
            local it = Items.Info(info.itemID) or { id = info.itemID, sellPrice = 0 }
            local count = info.stackCount or 1
            total = total + count
            table.insert(list, {
                bag = bag, slot = slot, id = info.itemID, count = count, name = it.name, link = info.hyperlink or it.link,
                icon = it.icon, sellPrice = it.sellPrice or 0, tier = Pet.Tier(it, bag, slot),
            })
        end
    end)
    table.sort(list, function(a, b)
        if a.tier ~= b.tier then return a.tier < b.tier end
        if a.sellPrice ~= b.sellPrice then return a.sellPrice < b.sellPrice end
        if a.count ~= b.count then return a.count < b.count end -- finish small stacks first
        if (a.name or "") ~= (b.name or "") then return (a.name or "") < (b.name or "") end
        return a.bag * 100 + a.slot < b.bag * 100 + b.slot
    end)
    return list, total
end

function Pet.State()
    local st = { has = Pet.Has() }
    if not st.has then return st end
    st.name = UnitName("pet")
    st.dead = UnitIsDead and UnitIsDead("pet") or false
    if C_PetInfo and C_PetInfo.GetPetHappiness then
        local h, dmg, loyalty = C_PetInfo.GetPetHappiness()
        st.happiness, st.damagePct, st.loyaltyRate = ns.Readable(h), ns.Readable(dmg), ns.Readable(loyalty)
    end
    st.happinessText = st.happiness and Pet.HAPPINESS[st.happiness] or nil
    st.losingLoyalty = st.loyaltyRate and st.loyaltyRate < 0 or false
    st.loyaltyText = Pet.Loyalty()
    st.trainingPoints = Pet.TrainingPoints()
    st.diet = (C_PetInfo and C_PetInfo.GetPetFoodTypes and C_PetInfo.GetPetFoodTypes()) or {}
    st.foods, st.foodCount = Pet.Foods()
    st.best = st.foods[1]
    st.lowFood = st.foodCount <= cfg().lowFood
    return st
end

-- Loyalty level text ("Loyalty Level 3" or a name) when the client gives it, else nil.
function Pet.Loyalty()
    local fn = (C_PetInfo and C_PetInfo.GetPetLoyalty) or GetPetLoyalty
    if not fn then return nil end
    local ok, v = pcall(fn)
    v = ok and ns.Readable(v) or nil
    if v == nil or v == "" then return nil end
    return tostring(v)
end

-- Unspent pet training points, or nil when the client doesn't say.
function Pet.TrainingPoints()
    local fn = (C_PetInfo and C_PetInfo.GetPetTrainingPoints) or GetPetTrainingPoints
    if not fn then return nil end
    local ok, total, spent = pcall(fn)
    total, spent = ok and ns.Readable(total) or nil, ok and ns.Readable(spent) or nil
    if not total then return nil end
    return { total = total, spent = spent or 0, free = total - (spent or 0) }
end

-- Out-of-combat macro for the Feed Pet button: cast Feed Pet, then use the food.
function Pet.FeedMacro(food)
    if not food then return nil end
    local spell = (C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(Pet.FEED_SPELL)) or "Feed Pet"
    return ("/cast %s\n/use %d %d"):format(spell, food.bag, food.slot)
end
