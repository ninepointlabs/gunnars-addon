-- Settings: Features · General · Warnings · Merchant · Bars · What's new · About.
local _, ns = ...
local UI = ns.UI

UI.SettingsSections = UI.SettingsSections or {}
local S = UI.SettingsSections

local TABS = { "Features", "General", "Warnings", "Merchant", "Bars", "What's new", "About" }
local tab = "Features"

-- Cycle a setting through steps (button label "400 shots" -> next value).
local function cycle(t, key, steps, after)
    return function()
        local nextV = steps[1]
        for i, v in ipairs(steps) do if v == t[key] then nextV = steps[i + 1] or steps[1] end end
        t[key] = nextV
        if after then after() end
        UI.Refresh()
    end
end
UI.Cycle = cycle

local function changed() ns.Fire("SUPPLIES_CHANGED") end
local F = ns.Features

-- One switch per feature. Off means fully off: no events, frames or messages.
S.Features = function(L, c)
    L:Text("Every feature has its own switch. Off means fully off: no events, no frames, no warnings or chat lines. Switching works without /reload.", { size = 13 })
    local group
    for _, d in ipairs(F.LIST) do
        if d.group ~= group then
            group = d.group
            L:Label(group)
        end
        local label = d.label .. (d.secure and "  " .. UI.Hex(UI.C.dim) .. "(button)|r" or "")
        if F.pending[d.key] ~= nil then label = label .. "  " .. UI.Hex(UI.C.warn) .. "after combat|r" end
        L:Check(label, F.Shown(d.key), function(v) F.Set(d.key, v) UI.Refresh() end, d.desc)
        L:Text(UI.Hex(UI.C.dim) .. d.desc .. "|r", { size = 11, indent = 30 })
    end
    L:Space(6)
    L:Buttons({
        { label = "All on", onClick = function() F.SetAll(true) UI.Refresh() end },
        { label = "All off", onClick = function() F.SetAll(false) UI.Refresh() end, tip = "Everything off: the window still opens with /gunnar." },
    })
    if ns.db.char.upgradedFrom then
        L:Text(UI.Hex(UI.C.dim) .. "You used " .. ns.db.char.upgradedFrom .. ": your old settings carried over, and the new bars and reminders started off.|r", { size = 12 })
    end
end

S.General = function(L, c)
    local g, ch = ns.db.global, ns.db.char
    L:Label("Needs attention panel")
    if F.On("panel") then
        L:Check("Only when something needs attention", ch.panel.onlyWhenNeeded, function(v) ch.panel.onlyWhenNeeded = v ns.Fire("PANEL_TOGGLE") end)
        L:Check("Lock its position", ch.panel.locked, function(v) ch.panel.locked = v end)
        L:Buttons({ { label = "Reset panel position", onClick = function() ch.panel.point = nil ns.Fire("PANEL_RESET") end } })
    else
        L:Text(UI.Hex(UI.C.dim) .. "Off. Turn it on in Features.|r", { size = 12 })
    end

    L:Label("Reminders")
    if F.On("reminders") then
        local r = ch.reminders
        L:Check("No Aspect on, or a travel aspect in a fight", r.aspect, function(v) r.aspect = v changed() end)
        L:Check("No tracking on", r.tracking, function(v) r.tracking = v changed() end)
        L:Check("Your pet isn't out", r.pet, function(v) r.pet = v changed() end)
        L:Check("The level 10 pet quest step", r.quest, function(v) r.quest = v changed() end)
    else
        L:Text(UI.Hex(UI.C.dim) .. "Off. Turn them on in Features.|r", { size = 12 })
    end

    L:Label("Window")
    L:Check("Debug messages", g.debug, function(v) g.debug = v end)
    L:Text(UI.Hex(UI.C.dim) .. "Slash: /gunnar (or /hunter) · ammo · pet · learn · protection · features · settings · about · panel · bars · protect [item] · unprotect [item] · debug|r", { size = 12 })
end

S.Warnings = function(L, c)
    local a, p = ns.db.char.ammo, ns.db.char.pet
    L:Label("Ammo")
    if not F.On("ammo") then L:Text(UI.Hex(UI.C.dim) .. "Ammo warnings are off (Features).|r", { size = 12 }) end
    L:Check("Warn when the ammo doesn't fit my weapon", a.mismatch, function(v) a.mismatch = v changed() end,
        "Bows and crossbows shoot arrows; guns shoot bullets.")
    L:Row({ title = "Low ammo at", sub = "Warn when this many shots or fewer are left.",
        button = { label = a.lowShots .. " shots", onClick = cycle(a, "lowShots", { 200, 300, 400, 600, 800, 1000 }, changed) } })
    L:Row({ title = "Almost out at", sub = "The warning turns red at this many shots.",
        button = { label = a.criticalShots .. " shots", onClick = cycle(a, "criticalShots", { 50, 100, 150, 200 }, changed) } })
    L:Row({ title = "Low ammo by time", sub = "Also warn when your usage estimate says fewer combat minutes than this are left.",
        button = { label = a.lowMinutes .. " min", onClick = cycle(a, "lowMinutes", { 5, 10, 15, 20, 30 }, changed) } })

    L:Label("Pet")
    if not F.On("petCare") then L:Text(UI.Hex(UI.C.dim) .. "Pet warnings are off (Features).|r", { size = 12 }) end
    L:Row({ title = "Low pet food at", sub = "Warn when this many items your pet eats, or fewer, are left.",
        button = { label = p.lowFood .. " items", onClick = cycle(p, "lowFood", { 5, 10, 15, 20, 30 }, changed) } })
end

S.Merchant = function(L, c)
    local m = ns.db.char.merchant
    L:Text("When you talk to a merchant, a small card next to its window shows the ammo and pet food it sells and how much to buy.", { size = 13 })
    if not F.On("restock") then L:Text(UI.Hex(UI.C.dim) .. "The restock card is off (Features).|r", { size = 12 }) end
    L:Check("Add Buy buttons (one click buys the suggested amount)", m.oneClick, function(v) m.oneClick = v ns.Fire("MERCHANT_SETTINGS") end,
        "Off by default. Each click buys once; the addon never buys on its own.")
    L:Row({ title = "Pet food to carry", sub = "The card suggests topping up to this many.",
        button = { label = m.foodTarget .. " items", onClick = cycle(m, "foodTarget", { 10, 20, 30, 40, 60 }) } })
    L:Text(UI.Hex(UI.C.dim) .. "Ammo: the best tier you can use at your level, enough to fill your quiver or pouch (slots × stack size), or four stacks without one.|r", { size = 12 })
end

local function barOptions(L, key, cfg, cells, label)
    L:Label(label)
    if not F.On(key) then
        L:Text(UI.Hex(UI.C.dim) .. "Off. Turn it on in Features.|r", { size = 12 })
        return
    end
    local refresh = function() ns.Fire("BARS_CHANGED") UI.Refresh() end
    for _, cell in ipairs(cells) do
        L:Check(cell[2], cfg.show[cell[1]], function(v)
            if InCombatLockdown() then ns.Print("Out of combat only.") return end
            cfg.show[cell[1]] = v refresh()
        end)
    end
    L:Check("Lock its position", cfg.locked, function(v) cfg.locked = v end)
    L:Check("Vertical", cfg.vertical, function(v)
        if InCombatLockdown() then ns.Print("Out of combat only.") return end
        cfg.vertical = v refresh()
    end)
    L:Row({ title = "Size", sub = "Scale of the bar.", button = { label = ("%d%%"):format((cfg.scale or 1) * 100),
        onClick = function()
            if InCombatLockdown() then ns.Print("Out of combat only.") return end
            cycle(cfg, "scale", { 0.8, 1, 1.2, 1.4 }, function() ns.Fire("BARS_CHANGED") end)()
        end } })
end

S.Bars = function(L, c)
    local ch = ns.db.char
    L:Text("Bars change only out of combat (Blizzard rule). Drag a bar to move it while it's unlocked. /gunnar bars puts them back.", { size = 13 })
    barOptions(L, "hunterBar", ch.hunterBar, { { "aspect", "Aspect button (left: fighting aspect, right: Cheetah, middle: Monkey)" },
        { "mark", "Hunter's Mark button" }, { "pet", "Pet button (call, revive or mend)" }, { "tracking", "Tracking button (left and right click)" } }, "Hunter bar")
    if F.On("hunterBar") then
        local known = ns.Hunter.KnownTracking()
        if #known > 1 then
            local left = ns.Hunter.TrackingPair()
            L:Row({ title = "Tracking on left click", sub = "Right click casts the next one you know.",
                button = { label = left or "?", onClick = function()
                    if InCombatLockdown() then ns.Print("Out of combat only.") return end
                    local nextV = known[1]
                    for i, n in ipairs(known) do if n == left then nextV = known[i + 1] or known[1] end end
                    ch.hunterBar.tracking = nextV
                    ns.Fire("BARS_CHANGED") UI.Refresh()
                end } })
        end
    end
    barOptions(L, "consumables", ch.consumables, { { "food", "Food" }, { "drink", "Drink" }, { "bandage", "Bandage" },
        { "health", "Healing potion" }, { "mana", "Mana potion" }, { "ammo", "Ammo (equips the right ammo when needed)" },
        { "petFood", "Pet food (Feed Pet)" } }, "Consumables bar")
    L:Label("Auto Shot bar and dead zone")
    if F.AnyOn("autoShot", "deadZone") then
        L:Check("Lock its position", ch.autoShot.locked, function(v) ch.autoShot.locked = v end)
        L:Text(UI.Hex(UI.C.dim) .. "The dead zone line sits just above the Auto Shot bar's spot. Drag the bar while Auto Shot is on to move both.|r", { size = 12 })
    else
        L:Text(UI.Hex(UI.C.dim) .. "Off. Turn them on in Features.|r", { size = 12 })
    end
end

S["What's new"] = function(L, c)
    for _, v in ipairs(ns.Data.WhatsNew) do
        L:Label(("Version %s · %s"):format(v.version, v.date))
        for _, line in ipairs(v.lines) do L:Text("·  " .. line, { size = 13 }) end
    end
end

S.About = function(L, c)
    local version = tostring(ns.VERSION)
    if not version:match("^v") then version = "v" .. version end
    L:Row({ icon = ns.ICON, title = ns.TITLE .. " " .. version,
        sub = "The full Hunter companion for World of Warcraft: Forever: supplies, your pet, aspects and tracking, the dead zone, and simple guides." })
    L:Label("Named for")
    L:Row({ icon = "Interface\\Icons\\INV_Weapon_Rifle_01", title = "Gunnar",
        sub = "Gunnar Hartmane, Dwarf Hunter of the Alliance, out of Coldridge Valley and Dun Morogh. This addon was built for him." })
    L:Text(UI.Hex(UI.C.dim) .. "If a red-bearded Dwarf is counting his bullets outside Kharanos, say hello.|r", { size = 12 })
    L:Label("Links")
    L:Link("Source and issues", "https://github.com/ninepointlabs/gunnars-addon")
    L:Label("Sister addons")
    L:Link("Tazu's Addon (Shaman)", "https://github.com/ninepointlabs/tazus-addon")
    L:Link("Andric's Addon (Priest)", "https://andricsaddon.myazerothlife.com")
    L:Link("Parzelle's Addon (Mage)", "https://parzelles-addon.myazerothlife.com")
    L:Link("Tristan's Addon (Paladin)", "https://tristans-addon.myazerothlife.com")
    L:Link("My Azeroth Life", "https://myazerothlife.com")
    L:Label("Credits")
    L:Row({ title = "Made by Nine Point Labs", sub = "Free and open source, MIT licence." })
    L:Row({ title = "Built on Blizzard's own Forever UI code", sub = "Every API it uses was checked against the Forever client's interface files (build 1.60.1.71309). See docs/API-CHECK.md in the source." })
    L:Text(UI.Hex(UI.C.dim) .. "Gunnar's Addon is an unofficial fan project, not affiliated with or endorsed by Blizzard Entertainment. World of Warcraft and Warcraft are trademarks of Blizzard Entertainment, Inc.|r", { size = 11 })
end

UI.RegisterPanel({
    key = "settings", label = "Settings",
    setSub = function(sub) for _, t in ipairs(TABS) do if t == sub then tab = sub end end end,
    render = function(L, c)
        L:Title("Settings")
        local items = {}
        for _, t in ipairs(TABS) do
            table.insert(items, { label = t, active = tab == t, onClick = function() tab = t UI.Refresh() end })
        end
        L:Tabs(items)
        local fn = S[tab] or S.General
        fn(L, c)
    end,
})
