-- Consumables bar (feature "consumables"): food, drink, bandage, healing and mana
-- potion, plus an ammo cell and a pet food cell.
--
-- Each cell shows the best item you carry for that job and uses exactly that
-- stack ("/use bag slot"). The ammo cell equips the right ammo when your slot is
-- empty or holds the wrong kind (from Ammo.State, the same logic as the ammo
-- warnings); otherwise it only shows your shots. The pet food cell feeds the
-- food marked Feed next (Pet.State and Pet.FeedMacro, the same as the Feed Pet
-- button). Out of combat the cells re-aim; in combat only counts change.
local _, ns = ...
local UI = ns.UI
local Cons = ns.Consumables

local CB = {}
ns.ConsumablesBar = CB

CB.bar = UI.SecureBar.New({
    name = "GunnarsConsumablesBar",
    cfg = function() return ns.db.char.consumables end,
    defaultPoint = { "BOTTOM", 0, 232 },
    afterClick = function() pcall(CB.Refresh) end,
})
local pending = false

-- The first bag stack of the ammo your weapon needs (to equip it).
local function ammoStack(kind)
    local found
    ns.Items.EachSlot(function(bag, slot, info)
        if not found and ns.Items.AmmoKind(info.itemID) == kind then found = { bag = bag, slot = slot, id = info.itemID } end
    end)
    return found
end
CB.AmmoStack = ammoStack

-- Pure: the cells the bar should show now (tests read it).
function CB.Specs()
    local out = {}
    if not ns.Features.On("consumables") or not ns.isHunter then return out end
    local show = ns.db.char.consumables.show
    local scan = Cons.Scan()
    for _, kind in ipairs(Cons.KINDS) do
        local k = scan[kind]
        if show[kind] and k.best then
            local b = k.best
            table.insert(out, { key = kind, icon = b.icon or Cons.ICON[kind], count = k.count,
                tipTitle = Cons.LABEL[kind], tipLines = { "Uses: " .. (b.name or "?") .. (b.amount > 0 and (" (" .. b.amount .. ")") or ""),
                    ("%d in your bags"):format(k.count) },
                macros = { [""] = Cons.UseMacro(b) } })
        end
    end
    if show.ammo then
        local st = ns.Ammo.State()
        if st.needs then
            local label = ns.Items.AMMO_LABEL[st.needs]
            local stack = st.canEquip and ammoStack(st.needs) or nil
            local warn = st.level == "low" or st.level == "critical" or st.level == "out" or st.mismatch
            table.insert(out, { key = "ammo", icon = (st.ammo and st.ammo.icon) or "Interface\\Icons\\INV_Ammo_Arrow_01",
                count = st.shots or "", tint = warn and UI.C.warn or nil,
                tipTitle = "Ammo", tipLines = stack and { "Click: equip the " .. label .. " in your bags." } or { ns.Ammo.Summary(st) or "" },
                macros = { [""] = stack and ("/use %d %d"):format(stack.bag, stack.slot) or nil } })
        end
    end
    if show.petFood and ns.Spells.Known("Feed Pet") then
        local pt = ns.Pet.State()
        if pt.has and not pt.dead and pt.best then
            table.insert(out, { key = "petFood", icon = pt.best.icon or ns.Pet.ICON, count = pt.foodCount,
                tint = pt.happiness and pt.happiness < 3 and UI.C.warn or nil,
                tipTitle = "Feed Pet", tipLines = { "Feeds: " .. (pt.best.name or "?") .. " (" .. ns.Pet.TIER_TEXT[pt.best.tier] .. ")",
                    pt.happinessText and ("Your pet is " .. pt.happinessText:lower() .. ".") or nil },
                macros = { [""] = ns.Pet.FeedMacro(pt.best) } })
        end
    end
    return out
end

function CB.Refresh()
    if not ns.db then return end
    if InCombatLockdown() then
        pending = true
        CB.Counts()
        return
    end
    pending = false
    if not ns.Features.On("consumables") then
        if CB.bar.holder then CB.bar:Clear() end
        return
    end
    CB.bar:Apply(CB.Specs())
end

-- In combat: counts only (bag scan, no attribute changes).
function CB.Counts()
    if not ns.Features.On("consumables") or not CB.bar.holder then return end
    local scan = Cons.Scan()
    CB.bar:Counts(function(key)
        if scan[key] then return scan[key].count end
        if key == "petFood" then return select(2, ns.Pet.Foods()) end
        return nil
    end)
end

function CB.AfterCombat()
    if pending then CB.Refresh() end
end

function CB.Shown() return CB.bar:Shown() end
