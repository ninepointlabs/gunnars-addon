-- Protection: what's protected, the sell and delete guards, items locked by hand.
local _, ns = ...
local UI = ns.UI

UI.RegisterPanel({
    key = "protection", label = "Protection",
    enabled = function() return ns.Features.On("protection") end,
    render = function(L, c)
        local p = ns.db.char.protect
        local changed = function() ns.Fire("PROTECTION_CHANGED") UI.Refresh() end
        L:Title("Protection", "Keep ammo, your quiver and pet food out of vendor, sort and delete mistakes.")

        L:Label("Protect")
        L:Check("Ammo (arrows and bullets)", p.ammo, function(v) p.ammo = v changed() end)
        L:Check("Quivers and ammo pouches", p.quiver, function(v) p.quiver = v changed() end)
        L:Check("Food your pet eats (while your pet is out)", p.petFood, function(v) p.petFood = v changed() end)

        L:Label("Guards")
        L:Check("Ask before deleting a protected item", p.deleteGuard, function(v) p.deleteGuard = v changed() end,
            "Closes Blizzard's delete dialog for a protected item and asks first. If you allow it, drag the item out again within a minute.")
        L:Check("Offer Buy back when a protected item is sold", p.sellGuard, function(v) p.sellGuard = v changed() end,
            "WoW doesn't let addons cancel a sale. The addon spots it at once and offers a one-click Buy back.")
        L:Check("Make Blizzard's Clean Up skip my quiver or pouch bag", p.ignoreQuiverInCleanUp, function(v)
            p.ignoreQuiverInCleanUp = v
            local n = ns.Protect.ApplyCleanUpFlag(v)
            ns.Print(n == 0 and "No quiver or pouch equipped." or (v and "Clean Up now skips your quiver/pouch bag." or "Clean Up sorts your quiver/pouch bag again."))
            changed()
        end, "Sets Blizzard's own \"Ignore this bag\" on the bag slot holding your quiver or pouch. Off by default because it changes a game setting.")
        L:Text(UI.Hex(UI.C.dim) .. "Blizzard's Sell All Junk only sells grey items, so ammo, quivers and pet food are never sold by it.|r", { size = 12, indent = 30 })

        L:Label("Locked by you")
        local any = false
        for id in pairs(p.items) do
            any = true
            local info = ns.Items.Info(id)
            L:Item(id, info and info.name or ("item " .. id), "Protected until you unlock it", nil, nil,
                { button = { label = "Unlock", onClick = function() ns.Protect.Lock(id, false) UI.Refresh() end } })
        end
        if not any then
            L:Text(UI.Hex(UI.C.dim) .. "Nothing yet. Type /gunnar protect and shift-click an item into the chat line, then press Enter. /gunnar unprotect does the opposite.|r", { size = 12 })
        end

        L:Label("For other addons")
        L:Text("Junk sellers and bag sorters can ask GunnarsAddon_IsProtected(bag, slot) or GunnarsAddon_IsItemProtected(itemID). They only honour it if their authors add support.", { size = 12 })
        L:Note("WoW doesn't let an addon cancel a vendor sale or a delete without breaking Blizzard's bags, and an addon may not delete items itself. So the guards ask, warn and offer Buy back; you always make the final click.")
    end,
})
