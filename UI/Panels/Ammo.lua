-- Ammo: weapon, ammo, count, usage estimate, quiver/pouch, ammo in bags.
local _, ns = ...
local UI = ns.UI
local Items = ns.Items

UI.RegisterPanel({
    key = "ammo", label = "Ammo",
    enabled = function() return ns.Features.On("ammo") end,
    badge = function()
        local n = 0
        for _, e in ipairs(ns.Attention.List(nil, { has = false }, true)) do if e.kind ~= "info" then n = n + 1 end end
        return n
    end,
    render = function(L, c)
        local st = ns.Ammo.State()
        local cfg = ns.db.char.ammo
        L:Title("Ammo", "What you shoot, how much is left, and how long it lasts at your pace.")

        L:Label("Ranged weapon")
        if st.weapon then
            L:Item(st.weapon.id, st.weapon.name or "?", st.needs and ("Shoots " .. Items.AMMO_LABEL[st.needs]) or ("Your " .. (st.weapon.label or "weapon") .. " needs no ammo"))
        else
            L:Row({ title = "No ranged weapon equipped", sub = "Bows and crossbows shoot arrows; guns shoot bullets." })
        end
        if not st.needs then
            L:Note("Thrown weapons and wands need no ammo.")
            return
        end

        L:Label("Ammo slot")
        if st.ammo then
            local chip = st.mismatch and { text = "Wrong type", kind = "bad" } or nil
            L:Item(st.ammo.id, st.ammo.name or "?",
                st.mismatch and ("These are " .. (Items.AMMO_LABEL[st.ammo.kind] or "?") .. "; your " .. st.weapon.label .. " needs " .. Items.AMMO_LABEL[st.needs] .. ".")
                    or (st.count and (st.count .. " in your bags") or "Count hidden right now"),
                nil, nil, chip and { chip = chip } or nil)
        else
            L:Row({ chip = { text = "Empty", kind = "bad" }, title = "No ammo equipped",
                sub = st.bag[st.needs] > 0 and ("You carry " .. st.bag[st.needs] .. " " .. Items.AMMO_LABEL[st.needs] .. ": right-click them to equip.") or ("Buy " .. Items.AMMO_LABEL[st.needs] .. ".") })
        end

        L:Label("How long it lasts")
        if st.capacity then
            L:Progress((st.holder.name or Items.HOLDER[st.needs]) .. " · " .. st.holder.slots .. " slots", st.shots or 0, st.capacity, (st.shots or 0) .. " / " .. st.capacity)
        end
        local fights = #cfg.fights
        if st.rate then
            L:Row({ title = ("%.0f shots per minute of combat"):format(st.rate),
                sub = ("From your last %d fights (%d min of combat). At this pace: %s."):format(fights, math.floor((st.loggedSecs or 0) / 60 + 0.5), ns.Ammo.FormatMinutes(st.minutes) or "?"),
                right = (st.shots or 0) .. " shots" })
        else
            L:Row({ title = (st.shots or 0) .. " shots left",
                sub = ("The minutes-left estimate starts after about %d s of logged combat (%d s so far, %d fights)."):format(ns.Ammo.MIN_SAMPLE, st.loggedSecs or 0, fights) })
        end
        L:Buttons({ { label = "Reset usage history", onClick = function() ns.Ammo.ResetUsage() UI.Refresh() end,
            tip = "Start the estimate over, e.g. after a big talent or weapon change." } })

        L:Label("Quiver or ammo pouch")
        if #st.holders == 0 then
            L:Row({ chip = { text = "None", kind = "info" }, title = "No " .. Items.HOLDER[st.needs] .. " equipped",
                sub = "A " .. Items.HOLDER[st.needs] .. " holds only " .. Items.AMMO_LABEL[st.needs] .. " and makes your ranged attacks faster. Only one quiver or pouch bonus counts." })
        end
        for _, h in ipairs(st.holders) do
            local ok = h.kind == st.needs
            L:Item(h.id, h.name or "?", ("Bag %d · %d slots · holds %s"):format(h.bag, h.slots, Items.AMMO_LABEL[h.kind]), nil, nil,
                { chip = ok and { text = "Fits", kind = "good" } or { text = "Wrong type", kind = "warn" } })
        end
        local up = ns.Attention.HolderUpgrade(st)
        if up then
            L:Item(up.id, up.name or "?", ("In your bags: %d slots. Equip it in a bag slot."):format(up.slots), nil, nil, { chip = { text = "Upgrade", kind = "good" } })
        end

        L:Label("Ammo in your bags")
        local any = false
        for id, e in pairs(st.bag.items) do
            any = true
            local info = Items.Info(id)
            L:Item(id, info and info.name or ("item " .. id), e.count .. " " .. Items.AMMO_LABEL[e.kind], nil, nil,
                { chip = e.kind == st.needs and { text = "Fits", kind = "good" } or { text = "Other weapon", kind = "neutral" } })
        end
        if not any then L:Text(UI.Hex(UI.C.dim) .. "None.|r") end
        L:Note(("Low-ammo warning at %d shots or %d combat minutes, \"almost out\" at %d. Change them in Settings › Warnings."):format(cfg.lowShots, cfg.lowMinutes, cfg.criticalShots))
        L:Note("Arrow and bullet are read from the item's subclass (classic ids 2 and 3, with the localized name as a fallback). WoW Forever's API docs don't list them; verify in game.")
    end,
})
