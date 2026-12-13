-- Pet: happiness, loyalty, diet and the food in your bags (best to feed first).
local _, ns = ...
local UI = ns.UI

UI.RegisterPanel({
    key = "pet", label = "Pet",
    enabled = function() return ns.Features.AnyOn("petCare", "feedButton") end,
    badge = function()
        local pt = ns.Pet.State()
        if not pt.has then return 0 end
        local n = 0
        for _, e in ipairs(ns.Attention.List({}, pt, true)) do if e.kind ~= "info" then n = n + 1 end end
        return n
    end,
    render = function(L, c)
        local pt = ns.Pet.State()
        local cfg = ns.db.char.pet
        L:Title("Pet", "Happiness, loyalty and the food in your bags.")
        if not pt.has then
            L:Row({ chip = { text = "No pet", kind = "neutral" }, title = "No hunter pet with you",
                sub = c.class == "HUNTER" and "Summon or tame a pet and this screen fills in." or "Pets are for Hunters." })
            local step = c.class == "HUNTER" and ns.Hunter.PetQuestStep(c.level)
            if step then
                L:Row({ icon = ns.Spells.Icon("Tame Beast"), chip = { text = "Pet quest", kind = "info" }, title = "Get your first pet",
                    sub = step.text, button = ns.Features.On("guides") and { label = "Steps", onClick = function() UI.Select("learn", "Class quests") end } or nil })
            elseif c.class == "HUNTER" and c.level < 10 then
                L:Text(UI.Hex(UI.C.dim) .. "You get your first pet from the level 10 Hunter quest, Taming the Beast.|r", { size = 12 })
            end
            L:Note("Happiness comes from C_PetInfo.GetPetHappiness: Happy, Content or Unhappy. WoW Forever gives no exact number, so the addon warns at Content and alerts at Unhappy.")
            return
        end

        L:Label("Mood")
        local kind = (pt.happiness == 3 and "good") or (pt.happiness == 2 and "warn") or "bad"
        L:Row({ icon = ns.Pet.ICON, chip = { text = pt.happinessText or "?", kind = kind }, title = pt.name or "Your pet",
            sub = (pt.damagePct and ("Deals " .. pt.damagePct .. "% damage. ") or "") ..
                (pt.losingLoyalty and "Losing loyalty: keep it happy or it may leave." or (pt.loyaltyRate and pt.loyaltyRate > 0 and "Gaining loyalty." or "")) })
        L:Text(UI.Hex(UI.C.dim) .. "Eats: " .. (#pt.diet > 0 and table.concat(pt.diet, ", ") or "?") .. "|r", { size = 12 })
        local extra = {}
        if pt.loyaltyText then table.insert(extra, "Loyalty: " .. pt.loyaltyText) end
        if pt.trainingPoints then table.insert(extra, ("Training points: %d free of %d"):format(pt.trainingPoints.free, pt.trainingPoints.total)) end
        if #extra > 0 then L:Text(UI.Hex(UI.C.dim) .. table.concat(extra, " · ") .. "|r", { size = 12 }) end
        if pt.trainingPoints and pt.trainingPoints.free > 0 then
            L:Row({ chip = { text = "Tip", kind = "info" }, title = "Your pet has training points to spend",
                sub = "Open Beast Training to teach it skills it learned from wild beasts, or visit a pet trainer for Growl and resistances." })
        end

        L:Label(("Food in your bags · %d"):format(pt.foodCount))
        if #pt.foods == 0 then
            L:Row({ chip = { text = "None", kind = "bad" }, title = "Nothing your pet eats", sub = "Buy food it likes at an inn or a food vendor; the merchant nudge points it out." })
        end
        for i, f in ipairs(pt.foods) do
            if i > 12 then
                L:Text(UI.Hex(UI.C.dim) .. "+" .. (#pt.foods - 12) .. " more stacks|r", { size = 12 })
                break
            end
            L:Item(f.id, f.name or "?", ns.Pet.TIER_TEXT[f.tier] .. (f.sellPrice > 0 and (" · vendor value " .. ns.Items.Money(f.sellPrice)) or ""),
                "x" .. f.count, nil, { chip = i == 1 and { text = "Feed next", kind = "good" } or nil })
        end

        L:Label("Feed Pet button")
        L:Text("One press, out of combat, casts Feed Pet on the food marked \"Feed next\". It shows only while your pet is out and you have food. Shift-drag it to move it.", { size = 12 })
        L:Check("Show the Feed Pet button", ns.Features.Shown("feedButton"), function(v) ns.Features.Set("feedButton", v) end)
        L:Check("Feed buff food (Well Fed) last", cfg.keepBuffFood, function(v) cfg.keepBuffFood = v ns.Fire("SUPPLIES_CHANGED") end)
        L:Check("Feed raw meat and fish (cooking ingredients) last", cfg.keepCookingMeat, function(v) cfg.keepCookingMeat = v ns.Fire("SUPPLIES_CHANGED") end)
        L:Note("Order: food you can't eat first, then plain food, then (if kept) cooking ingredients and buff food. Within each group, the lowest vendor value goes first, then the smallest stack.")
        L:Note("WoW Forever doesn't document how food level affects happiness, so the addon doesn't guess. If your pet refuses a food, it's probably too low level for it.")
        L:Note("\"Well Fed\" is found by reading the item's tooltip in English.")
    end,
})
