-- Settings: General · Warnings · Merchant · About.
local _, ns = ...
local UI = ns.UI

UI.SettingsSections = UI.SettingsSections or {}
local S = UI.SettingsSections

local TABS = { "General", "Warnings", "Merchant", "About" }
local tab = "General"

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

S.General = function(L, c)
    local g, ch = ns.db.global, ns.db.char
    L:Label("Needs attention panel")
    L:Check("Show the small on-screen panel", ch.panel.enabled, function(v) ch.panel.enabled = v ns.Fire("PANEL_TOGGLE") end)
    L:Check("Only when something needs attention", ch.panel.onlyWhenNeeded, function(v) ch.panel.onlyWhenNeeded = v ns.Fire("PANEL_TOGGLE") end)
    L:Check("Lock its position", ch.panel.locked, function(v) ch.panel.locked = v end)
    L:Buttons({ { label = "Reset panel position", onClick = function() ch.panel.point = nil ns.Fire("PANEL_RESET") end } })

    L:Label("Window & tooltips")
    L:Check("Show minimap button", not g.minimap.hide, function(v) g.minimap.hide = not v ns.Fire("MINIMAP_TOGGLE") end)
    L:Check("\"Protected\" line on item tooltips", g.tooltip.enabled, function(v) g.tooltip.enabled = v end)
    L:Check("Debug messages", g.debug, function(v) g.debug = v end)
    L:Text(UI.Hex(UI.C.dim) .. "Slash: /gunnar (or /hunter) · /gunnar ammo · pet · protect [item] · unprotect [item] · settings · about · panel · debug|r", { size = 12 })
end

S.Warnings = function(L, c)
    local a, p = ns.db.char.ammo, ns.db.char.pet
    L:Label("Ammo")
    L:Check("Warn about ammo", a.warn, function(v) a.warn = v changed() end)
    L:Check("Warn when the ammo doesn't fit my weapon", a.mismatch, function(v) a.mismatch = v changed() end,
        "Bows and crossbows shoot arrows; guns shoot bullets.")
    L:Row({ title = "Low ammo at", sub = "Warn when this many shots or fewer are left.",
        button = { label = a.lowShots .. " shots", onClick = cycle(a, "lowShots", { 200, 300, 400, 600, 800, 1000 }, changed) } })
    L:Row({ title = "Almost out at", sub = "The warning turns red at this many shots.",
        button = { label = a.criticalShots .. " shots", onClick = cycle(a, "criticalShots", { 50, 100, 150, 200 }, changed) } })
    L:Row({ title = "Low ammo by time", sub = "Also warn when your usage estimate says fewer combat minutes than this are left.",
        button = { label = a.lowMinutes .. " min", onClick = cycle(a, "lowMinutes", { 5, 10, 15, 20, 30 }, changed) } })

    L:Label("Pet")
    L:Check("Warn about pet happiness and food", p.warn, function(v) p.warn = v changed() end)
    L:Row({ title = "Low pet food at", sub = "Warn when this many items your pet eats, or fewer, are left.",
        button = { label = p.lowFood .. " items", onClick = cycle(p, "lowFood", { 5, 10, 15, 20, 30 }, changed) } })
end

S.Merchant = function(L, c)
    local m = ns.db.char.merchant
    L:Text("When you talk to a merchant, a small card next to its window shows the ammo and pet food it sells and how much to buy.", { size = 13 })
    L:Check("Show the restock card at merchants", m.nudge, function(v) m.nudge = v ns.Fire("MERCHANT_SETTINGS") end)
    L:Check("Add Buy buttons (one click buys the suggested amount)", m.oneClick, function(v) m.oneClick = v ns.Fire("MERCHANT_SETTINGS") end,
        "Off by default. Each click buys once; the addon never buys on its own.")
    L:Row({ title = "Pet food to carry", sub = "The card suggests topping up to this many.",
        button = { label = m.foodTarget .. " items", onClick = cycle(m, "foodTarget", { 10, 20, 30, 40, 60 }) } })
    L:Text(UI.Hex(UI.C.dim) .. "Ammo: the suggestion fills your quiver or pouch (slots × stack size), or four stacks without one.|r", { size = 12 })
end

S.About = function(L, c)
    local version = tostring(ns.VERSION)
    if not version:match("^v") then version = "v" .. version end
    L:Row({ icon = ns.ICON, title = ns.TITLE .. " " .. version,
        sub = "The Hunter's supply sergeant for World of Warcraft: Forever: ammo, pet food and a full bag never end a session early." })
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
