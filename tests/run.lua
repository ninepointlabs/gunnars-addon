-- Headless tests. Run from the repo root:  lua5.1 tests/run.lua
package.path = "./tests/?.lua;" .. package.path
local M = require("wow_mock")
M.Install()
local S = M.state

local printed = {}
rawset(_G, "print", function(...)
    local parts = {}
    for i = 1, select("#", ...) do parts[i] = tostring((select(i, ...))) end
    table.insert(printed, table.concat(parts, " "))
end)

local passed, failed = 0, 0
local ns -- loaded below

local function test(name, fn)
    local ok, err = pcall(fn)
    if ok then passed = passed + 1 else
        failed = failed + 1
        io.stderr:write("FAIL " .. name .. ": " .. tostring(err) .. "\n")
        M.RemoveSecrets()
        S.combat = false
    end
end
local function eq(a, b, msg) if a ~= b then error((msg or "") .. " expected " .. tostring(b) .. ", got " .. tostring(a), 2) end end
local function truthy(v, msg) if not v then error(msg or "expected truthy", 2) end end
local function falsy(v, msg) if v then error((msg or "expected falsy") .. " (got " .. tostring(v) .. ")", 2) end end
local function textHas(pattern)
    for _, t in ipairs(M.texts) do if t:find(pattern, 1, true) then return true end end
    return false
end
local function printedHas(pattern)
    for _, t in ipairs(printed) do if t:find(pattern, 1, true) then return true end end
    return false
end

-- Items used across tests (ids are only test fixtures).
local GUN, BOW = M.Item(2508, { name = "Old Blunderbuss", classID = 2, subclassID = 3 }), M.Item(2504, { name = "Worn Shortbow", classID = 2, subclassID = 2 })
local WAND = M.Item(5069, { name = "Fire Wand", classID = 2, subclassID = 19 })
local SHOT = M.Item(2516, { name = "Light Shot", classID = 6, subclassID = 3, subType = "Bullet", stack = 200, sellPrice = 0 })
local ARROW = M.Item(2512, { name = "Rough Arrow", classID = 6, subclassID = 2, subType = "Arrow", stack = 200, sellPrice = 0 })
local POUCH = M.Item(5441, { name = "Small Shot Pouch", classID = 11, subclassID = 3 })
local QUIVER = M.Item(5439, { name = "Small Quiver", classID = 11, subclassID = 2 })
local BIGQUIVER = M.Item(7278, { name = "Light Leather Quiver", classID = 11, subclassID = 2 })
local JERKY = M.Item(117, { name = "Tough Jerky", classID = 0, subclassID = 5, stack = 20, sellPrice = 1 })
local RIBS = M.Item(2888, { name = "Beer Basted Boar Ribs", classID = 0, subclassID = 5, stack = 20, sellPrice = 10 })
local MEAT = M.Item(769, { name = "Chunk of Boar Meat", classID = 7, subclassID = 8, stack = 10, sellPrice = 4 })
local BREAD = M.Item(4540, { name = "Tough Hunk of Bread", classID = 0, subclassID = 5, stack = 20, sellPrice = 1 })
local LINEN = M.Item(2589, { name = "Linen Cloth", classID = 7, subclassID = 5, stack = 20, sellPrice = 13 })

-- Gunnar today: a gun, Light Shot in a 6-slot... no: Small Shot Pouch (8 slots), no pet.
local function gunnar(o)
    o = o or {}
    M.Reset()
    S.inventory[18] = o.weapon or GUN
    S.inventory[0] = o.ammo == nil and SHOT or (o.ammo or nil)
    if o.pouch ~= false then M.EquipBag(1, o.pouch or POUCH, o.pouchSize or 8) end
    local n = o.shots or 1200
    local slot = 1
    while n > 0 do
        local c = math.min(200, n)
        M.Put(o.pouch ~= false and 1 or 0, slot, o.ammoItem or SHOT, c)
        slot, n = slot + 1, n - c
    end
    M.Put(0, 16, LINEN, 5)
    if ns and ns.db then ns.db.char.ammo.fights = {} end
end

local function withPet(o)
    o = o or {}
    S.pet = { name = "Snarl", happiness = o.happiness or 3, dmg = o.dmg or 125, loyalty = o.loyalty or 1, diet = { "Meat", "Bread" },
        eats = { [JERKY] = true, [RIBS] = true, [MEAT] = true, [BREAD] = true } }
end

local function renderAll(label)
    for _, key in ipairs(ns.PanelOrder) do
        M.texts = {}
        ns.UI.Open(key)
        for _, t in ipairs(M.texts) do
            if t:find("This panel hit an error", 1, true) then error(label .. "/" .. key .. ": " .. t) end
        end
    end
    for _, sub in ipairs(ns.LearnTabs) do
        M.texts = {}
        ns.UI.Open("learn", sub)
        for _, t in ipairs(M.texts) do
            if t:find("This panel hit an error", 1, true) then error(label .. "/learn/" .. sub .. ": " .. t) end
        end
    end
    for _, sub in ipairs({ "Features", "General", "Warnings", "Merchant", "Bars", "What's new", "About" }) do
        M.texts = {}
        ns.UI.Open("settings", sub)
        for _, t in ipairs(M.texts) do
            if t:find("This panel hit an error", 1, true) then error(label .. "/settings/" .. sub .. ": " .. t) end
        end
    end
end

----------------------------------------------------------------------------
test("toc files match between plain and _Forever", function()
    local a, b = io.open("GunnarsAddon.toc"):read("*a"), io.open("GunnarsAddon_Forever.toc"):read("*a")
    eq(a, b)
    truthy(a:find("## Interface: 16001", 1, true), "interface")
    truthy(a:find("## Title: Gunnar's Addon", 1, true), "title")
    truthy(a:find("## X-Website: https://github.com/ninepointlabs/gunnars-addon", 1, true), "website")
    truthy(a:find("## Version: @project-version@", 1, true), "packager version")
    truthy(a:find("## SavedVariables: GunnarsAddonDB", 1, true), "saved variables")
    truthy(a:find("## SavedVariablesPerCharacter: GunnarsAddonCharDB", 1, true), "per-character saved variables")
    for line in a:gmatch("[^\n]+") do
        if not line:match("^##") and line:match("%S") then truthy(io.open((line:gsub("\\", "/"))), "missing " .. line) end
    end
    falsy(a:find("Bindings.xml", 1, true), "no Bindings.xml")
    falsy(io.open("Bindings.xml"), "no Bindings.xml file")
end)

test("no Tazu or Shaman leftovers in the addon code", function()
    local files = {}
    for line in io.open("GunnarsAddon.toc"):read("*a"):gmatch("[^\n]+") do
        if not line:match("^##") and line:match("%S") then table.insert(files, (line:gsub("\\", "/"))) end
    end
    for _, path in ipairs(files) do
        local src = io.open(path):read("*a")
        for _, bad in ipairs({ "TazusAddon", "SLASH_TAZU", '"/tazu', "Totem", "Imbue", "SpecAccent", "ActiveSpec" }) do
            falsy(src:find(bad, 1, true), path .. " contains " .. bad)
        end
        if path ~= "UI/Panels/Options.lua" and path ~= "UI/Widgets.lua" then
            falsy(src:find("Tazu", 1, true), path .. " mentions Tazu")
            falsy(src:find("Shaman", 1, true), path .. " mentions Shaman")
        end
    end
end)

----------------------------------------------------------------------------
gunnar()
ns = M.LoadAddon("GunnarsAddon_Forever.toc", ".")
M.Fire("PLAYER_LOGIN")
M.RunTimers()

test("login: saved variables, slash commands, hooks", function()
    truthy(GunnarsAddonDB and GunnarsAddonCharDB, "saved variables created")
    eq(ns.db.char.ammo.lowShots, 400)
    eq(SLASH_GUNNARSADDON1, "/gunnar")
    eq(SLASH_GUNNARSADDON2, "/hunter")
    truthy(M.hooks.StaticPopup_Show, "delete guard hooked StaticPopup_Show")
    truthy(M.tooltipHook, "tooltip post-call installed")
    truthy(ns.isHunter)
    falsy(ns.disabled)
end)

test("DB.Init keeps saved values and fills defaults", function()
    local _, ch = ns.DB.Init({}, { ammo = { lowShots = 600 }, protect = { items = { [5] = true } } })
    eq(ch.ammo.lowShots, 600)
    eq(ch.ammo.criticalShots, 100)
    truthy(ch.protect.items[5])
    eq(ch.pet.lowFood, 10)
    GunnarsAddonDB, GunnarsAddonCharDB = ns.DB.Init(GunnarsAddonDB, GunnarsAddonCharDB)
end)

----------------------------------------------------------------------------
test("ammo: gun + bullets in an 8-slot shot pouch", function()
    gunnar({ shots = 1200 })
    local st = ns.Ammo.State()
    eq(st.needs, "bullet")
    eq(st.weapon.kind, "gun")
    eq(st.ammo.kind, "bullet")
    eq(st.count, 1200)
    eq(st.shots, 1200)
    eq(st.holder.kind, "bullet")
    eq(st.capacity, 1600, "8 slots x 200")
    falsy(st.mismatch)
    falsy(st.holderMismatch)
    eq(st.level, "ok")
    eq(ns.Ammo.FillTarget(st), 400)
end)

test("ammo: low, critical and out thresholds", function()
    gunnar({ shots = 350 })
    eq(ns.Ammo.State().level, "low")
    gunnar({ shots = 80 })
    eq(ns.Ammo.State().level, "critical")
    gunnar({ shots = 0, ammo = SHOT })
    eq(ns.Ammo.State().level, "out")
    ns.db.char.ammo.lowShots = 200
    gunnar({ shots = 350 })
    eq(ns.Ammo.State().level, "ok", "threshold is configurable")
    ns.db.char.ammo.lowShots = 400
end)

test("ammo: wrong type (bow with bullets), wrong holder, equip from bags", function()
    gunnar({ weapon = BOW, shots = 600 })
    local st = ns.Ammo.State()
    eq(st.needs, "arrow")
    truthy(st.mismatch, "bullets in a bow")
    truthy(st.holderMismatch, "shot pouch with a bow")
    eq(st.shots, 0, "bullets don't count as shots for a bow")
    local ids = {}
    for _, e in ipairs(ns.Attention.List(st, { has = false })) do ids[e.id] = e end
    truthy(ids.wrongAmmo, "wrong ammo entry")
    eq(ids.wrongAmmo.kind, "bad")
    truthy(ids.wrongHolder, "wrong holder entry")
    falsy(ids.ammoOut, "mismatch reported once, not also as out")

    M.Put(0, 5, ARROW, 200)
    st = ns.Ammo.State()
    truthy(st.canEquip, "arrows in bags can be equipped")
    truthy(ns.Attention.List(st, { has = false })[1].detail:find("200 arrows in your bags", 1, true))
end)

test("ammo: no ammo slot, wand, no ranged weapon", function()
    gunnar({ ammo = false })
    S.inventory[0] = nil
    local ids = {}
    for _, e in ipairs(ns.Attention.List(nil, { has = false })) do ids[e.id] = true end
    truthy(ids.equipAmmo, "bullets in bags but slot empty")

    gunnar({ weapon = WAND })
    local st = ns.Ammo.State()
    eq(st.needs, nil)
    eq(st.level, "none")
    eq(#ns.Attention.List(st, { has = false }), 0, "a wand needs nothing")

    gunnar()
    S.inventory[18] = nil
    eq(ns.Ammo.State().level, "none")
end)

test("ammo: no quiver/pouch -> tip; upgrade in bags read from tooltip", function()
    gunnar({ weapon = BOW, ammoItem = ARROW, ammo = ARROW, pouch = false, shots = 800 })
    local st = ns.Ammo.State()
    truthy(st.noHolder)
    eq(st.capacity, nil)
    eq(ns.Ammo.FillTarget(st), 0, "four stacks without a quiver: 800 carried")
    local ids = {}
    for _, e in ipairs(ns.Attention.List(st, { has = false })) do ids[e.id] = e end
    truthy(ids.noHolder)
    eq(ids.noHolder.kind, "info")

    M.Put(0, 9, BIGQUIVER, 1)
    S.tooltips["0:9"] = { "Light Leather Quiver", "Soulbound", "8 Slot Quiver" }
    ids = {}
    for _, e in ipairs(ns.Attention.List(ns.Ammo.State(), { has = false })) do ids[e.id] = e end
    truthy(ids.holderUpgrade, "quiver in bags is an upgrade over none")
    falsy(ids.noHolder, "upgrade replaces the plain tip")

    gunnar({ weapon = BOW, ammoItem = ARROW, ammo = ARROW, pouch = QUIVER, pouchSize = 10, shots = 800 })
    M.Put(0, 9, BIGQUIVER, 1)
    S.tooltips["0:9"] = { "Light Leather Quiver", "8 Slot Quiver" }
    eq(ns.Attention.HolderUpgrade(ns.Ammo.State()), nil, "8 slots isn't an upgrade over 10")
end)

test("ammo usage: learned per fight, minutes left, odd fights skipped", function()
    gunnar({ shots = 1000 })
    S.time = 1000
    ns.Ammo.FightStart()
    M.Clear(1, 1) M.Put(1, 1, SHOT, 140) -- 60 shots
    S.time = 1030
    local rec = ns.Ammo.FightEnd()
    eq(rec.shots, 60)
    eq(rec.secs, 30)
    eq(ns.Ammo.State().rate, nil, "30 s isn't enough yet")
    S.time = 2000
    ns.Ammo.FightStart()
    M.Clear(1, 1) M.Put(1, 1, SHOT, 80) -- 60 more
    S.time = 2030
    ns.Ammo.FightEnd()
    local st = ns.Ammo.State()
    eq(math.floor(st.rate + 0.5), 120, "120 shots in 60 s of combat")
    eq(st.shots, 880)
    eq(math.floor(st.minutes * 10 + 0.5), 73, "880 / 120 = 7.3 min")
    eq(st.level, "low", "under 10 combat minutes counts as low")
    truthy(ns.Ammo.Summary(st):find("about 7 min of combat", 1, true))

    -- Bought ammo mid-fight, swapped ammo, too short: skipped.
    local n = #ns.db.char.ammo.fights
    ns.Ammo.FightStart() M.Put(1, 7, SHOT, 200) S.time = S.time + 20
    eq(ns.Ammo.FightEnd(), nil, "count went up")
    ns.Ammo.FightStart() S.inventory[0] = ARROW S.time = S.time + 20
    eq(ns.Ammo.FightEnd(), nil, "different ammo")
    S.inventory[0] = SHOT
    ns.Ammo.FightStart() S.time = S.time + 1
    eq(ns.Ammo.FightEnd(), nil, "too short")
    eq(#ns.db.char.ammo.fights, n)

    -- Via events, too.
    S.time = 5000
    M.Fire("PLAYER_REGEN_DISABLED")
    M.Clear(1, 1) M.Put(1, 1, SHOT, 50)
    S.time = 5010
    M.Fire("PLAYER_REGEN_ENABLED")
    eq(#ns.db.char.ammo.fights, n + 1)
    M.RunTimers()
    ns.Ammo.ResetUsage()
    eq(#ns.db.char.ammo.fights, 0)
end)

test("ammo: secret count is unknown, never compared", function()
    gunnar({ shots = 1000 })
    M.InstallSecrets()
    S.secretAmmo = true
    ns.Ammo.FightStart()
    eq(ns.Ammo.FightEnd(), nil, "no fight logged from a secret count")
    local st = ns.Ammo.State()
    eq(st.count, nil)
    eq(st.level, "unknown")
    renderAll("secret")
    M.RemoveSecrets()
end)

----------------------------------------------------------------------------
test("pet: no pet -> quiet", function()
    gunnar()
    local pt = ns.Pet.State()
    falsy(pt.has)
    for _, e in ipairs(ns.Attention.List(nil, pt)) do falsy(e.id:find("pet", 1, true) or e.id:find("Food", 1, true), e.id) end
end)

test("pet: happiness levels, loyalty, low food", function()
    gunnar()
    withPet({ happiness = 2, dmg = 100 })
    M.Put(0, 3, JERKY, 4)
    local pt = ns.Pet.State()
    truthy(pt.has)
    eq(pt.happinessText, "Content")
    eq(pt.foodCount, 4)
    truthy(pt.lowFood)
    local ids = {}
    for _, e in ipairs(ns.Attention.List({}, pt)) do ids[e.id] = e end
    eq(ids.petContent.kind, "warn")
    truthy(ids.lowFood)

    withPet({ happiness = 1, dmg = 75, loyalty = -1 })
    ids = {}
    for _, e in ipairs(ns.Attention.List({}, ns.Pet.State())) do ids[e.id] = e end
    eq(ids.petUnhappy.kind, "bad")
    truthy(ids.petUnhappy.detail:find("75%", 1, true))
    truthy(ids.petLoyalty)

    M.Clear(0, 3)
    ids = {}
    for _, e in ipairs(ns.Attention.List({}, ns.Pet.State())) do ids[e.id] = e end
    truthy(ids.noFood)
    truthy(ids.noFood.detail:find("Meat, Bread", 1, true))
end)

test("pet food order: useless to you first, cheapest, buff food and cooking meat last", function()
    gunnar()
    withPet()
    M.Put(0, 3, RIBS, 5)
    S.tooltips["0:3"] = { "Beer Basted Boar Ribs", "Use: Restores 61 health. If you spend at least 10 seconds eating you will become well fed." }
    M.Put(0, 4, JERKY, 10)
    M.Put(0, 5, MEAT, 3)
    M.Put(0, 6, BREAD, 2)
    local foods = ns.Pet.Foods()
    eq(foods[1].id, MEAT, "raw meat first (you can't eat it)")
    eq(foods[2].id, BREAD, "then plain food, smaller stack first at the same price")
    eq(foods[3].id, JERKY)
    eq(foods[4].id, RIBS, "buff food last")
    eq(foods[4].tier, 4)
    eq(#foods, 4, "Linen Cloth isn't food")

    ns.db.char.pet.keepCookingMeat = true
    foods = ns.Pet.Foods()
    eq(foods[1].id, BREAD)
    eq(foods[3].id, MEAT, "cooking ingredient kept")
    ns.db.char.pet.keepCookingMeat = false
    ns.db.char.pet.keepBuffFood = false
    eq(ns.Pet.Foods()[4].id, RIBS, "buff food is then plain food: dearest last")
    ns.db.char.pet.keepBuffFood = true

    eq(ns.Pet.FeedMacro(ns.Pet.State().best), "/cast Feed Pet\n/use 0 5")
end)

test("Feed Pet button: secure macro, only with a pet and food, frozen in combat", function()
    gunnar()
    ns.FeedButton.Refresh()
    local b = _G.GunnarsFeedPetButton
    falsy(b:IsShown(), "no pet")
    withPet({ happiness = 2 })
    M.Put(0, 4, JERKY, 10)
    ns.FeedButton.Refresh()
    truthy(b:IsShown())
    eq(b:GetAttribute("type"), "macro")
    eq(b:GetAttribute("macrotext"), "/cast Feed Pet\n/use 0 4")
    S.combat = true
    M.Clear(0, 4) M.Put(0, 6, JERKY, 10)
    ns.FeedButton.Refresh()
    eq(b:GetAttribute("macrotext"), "/cast Feed Pet\n/use 0 4", "no changes in combat")
    S.combat = false
    ns.FeedButton.Refresh()
    eq(b:GetAttribute("macrotext"), "/cast Feed Pet\n/use 0 6")
    ns.Features.Set("feedButton", false)
    ns.FeedButton.Refresh()
    falsy(b:IsShown())
    eq(b:GetAttribute("type"), nil)
    ns.Features.Set("feedButton", true)
end)

----------------------------------------------------------------------------
test("merchant: finds your ammo and pet food, suggests a fill, buys only on request", function()
    gunnar({ shots = 400 })
    withPet()
    M.Put(0, 4, JERKY, 5)
    S.merchant = {
        { id = ARROW, price = 10, stackCount = 200 },
        { id = SHOT, price = 10, stackCount = 200, maxStack = 200 },
        { id = JERKY, price = 25, stackCount = 5 },
        { id = BREAD, price = 25, stackCount = 5, extended = true },
        { id = LINEN, price = 50, stackCount = 1 },
    }
    M.Fire("MERCHANT_SHOW")
    local list = ns.Merchant.Scan()
    eq(#list, 3, "arrows, shot, jerky; extended-cost and cloth skipped")
    local s = ns.Merchant.Suggest(list)
    eq(s.ammo.item.id, SHOT, "bullets for a gun")
    eq(s.ammo.qty, 1200, "fill the 8-slot pouch: 1600 - 400")
    eq(s.ammo.cost, 60)
    eq(s.food.item.id, JERKY)
    eq(s.food.qty, 15, "top up to 20")
    eq(#M.bought, 0, "nothing bought by itself")

    local rows, note = ns.MerchantCard.View()
    eq(#rows, 2)
    truthy(rows[1].sub:find("buy 1200", 1, true))
    truthy(note and note:find("arrows", 1, true), "mentions the arrows it can't use")

    eq(ns.Merchant.Buy(2, 1200), 1200)
    eq(#M.bought, 6, "split into 200s")
    eq(M.bought[1].qty, 200)
    S.money = 5
    eq(ns.Merchant.Buy(2, 1200), 0, "can't afford")
    eq(#M.bought, 6)
    M.Fire("MERCHANT_CLOSED")
    eq(ns.Merchant.Buy(2, 200), 0, "merchant closed")
end)

test("merchant: full pouch suggests nothing; bundles round up", function()
    gunnar({ shots = 1600 })
    S.merchant = { { id = SHOT, price = 10, stackCount = 200 } }
    M.Fire("MERCHANT_SHOW")
    eq(ns.Merchant.Suggest().ammo.qty, 0)
    gunnar({ shots = 1550 })
    S.merchant = { { id = SHOT, price = 10, stackCount = 200 } }
    eq(ns.Merchant.Suggest().ammo.qty, 200, "50 short -> one bundle of 200")
    M.Fire("MERCHANT_CLOSED")
end)

----------------------------------------------------------------------------
test("protection: what's protected", function()
    gunnar()
    eq(ns.Protect.Reason(SHOT), "ammo")
    eq(ns.Protect.Reason(POUCH), "quiver or pouch")
    eq(ns.Protect.Reason(JERKY), nil, "pet food only while a pet is out")
    withPet()
    eq(ns.Protect.Reason(JERKY), "pet food")
    eq(ns.Protect.Reason(LINEN), nil)
    ns.Protect.Lock(LINEN, true)
    eq(ns.Protect.Reason(LINEN), "locked by you")
    ns.Protect.Lock(LINEN, false)
    eq(ns.Protect.Reason(LINEN), nil)
    ns.db.char.protect.ammo = false
    eq(ns.Protect.Reason(SHOT), nil)
    ns.db.char.protect.ammo = true
    -- Public API for other addons.
    truthy(GunnarsAddon_IsProtected(1, 1), "bullets in the pouch")
    falsy(GunnarsAddon_IsProtected(0, 16), "linen")
    truthy(GunnarsAddon_IsItemProtected(SHOT))
end)

test("delete guard: Blizzard's dialog is closed and we ask; Allow lets one delete through", function()
    gunnar()
    M.popups, M.hidden = {}, {}
    StaticPopup_Show("DELETE_ITEM", "Light Shot", nil, { itemGUID = "Item-" .. SHOT })
    eq(M.hidden[1], "DELETE_ITEM", "Blizzard's dialog closed")
    eq(M.popups[#M.popups].which, "GUNNARS_ADDON_PROTECTED_DELETE")
    eq(M.popups[#M.popups].a2, "ammo")

    StaticPopupDialogs.GUNNARS_ADDON_PROTECTED_DELETE.OnAccept(nil, { id = SHOT })
    M.hidden = {}
    StaticPopup_Show("DELETE_ITEM", "Light Shot", nil, { itemGUID = "Item-" .. SHOT })
    eq(#M.hidden, 0, "allowed once")
    StaticPopup_Show("DELETE_ITEM", "Light Shot", nil, { itemGUID = "Item-" .. SHOT })
    eq(#M.hidden, 1, "and only once")

    M.hidden = {}
    S.cursor = LINEN
    StaticPopup_Show("DELETE_ITEM", "Linen Cloth")
    eq(#M.hidden, 0, "unprotected items pass")
    S.cursor = POUCH
    StaticPopup_Show("DELETE_GOOD_ITEM", "Small Shot Pouch")
    eq(M.hidden[1], "DELETE_GOOD_ITEM", "cursor item is used when there's no GUID")
    eq(S.cursor, nil, "item put back")
    M.hidden = {}
    StaticPopup_Show("CONFIRM_LEARN", "x")
    eq(#M.hidden, 0, "other dialogs untouched")
    ns.db.char.protect.deleteGuard = false
    StaticPopup_Show("DELETE_ITEM", "Light Shot", nil, { itemGUID = "Item-" .. SHOT })
    eq(#M.hidden, 0, "guard off")
    ns.db.char.protect.deleteGuard = true
end)

test("sell guard: a protected item in buyback -> Buy back prompt; old sales ignored", function()
    gunnar()
    S.buyback = { M.Link(LINEN) }
    M.Fire("MERCHANT_SHOW")
    M.popups = {}
    eq(ns.Protect.CheckBuyback(), nil, "nothing new")
    table.insert(S.buyback, M.Link(LINEN))
    eq(ns.Protect.CheckBuyback(), nil, "new but not protected")
    table.insert(S.buyback, M.Link(SHOT))
    M.Fire("MERCHANT_UPDATE")
    local p = M.popups[#M.popups]
    eq(p.which, "GUNNARS_ADDON_BUYBACK")
    eq(p.a2, "ammo")
    M.popups = {}
    M.Fire("MERCHANT_UPDATE")
    eq(#M.popups, 0, "no repeat for the same sale")
    StaticPopupDialogs.GUNNARS_ADDON_BUYBACK.OnAccept(nil, p.data)
    eq(M.boughtBack[1], 3, "bought back the right entry")
    M.Fire("MERCHANT_CLOSED")
end)

test("Clean Up: opt-in Ignore this bag on the quiver's bag", function()
    gunnar()
    eq(ns.Protect.ApplyCleanUpFlag(true), 1)
    eq(M.bagFlags[1], true)
    ns.Protect.ApplyCleanUpFlag(false)
    eq(M.bagFlags[1], false)
    falsy(ns.db.char.protect.ignoreQuiverInCleanUp, "off by default")
end)

test("tooltip line on protected items", function()
    gunnar()
    local added = {}
    local tip = setmetatable({ AddLine = function(_, s) table.insert(added, s) end }, { __index = GameTooltip })
    rawset(_G, "GameTooltip", tip)
    M.tooltipHook(tip, { id = SHOT })
    truthy(added[1] and added[1]:find("Protected by Gunnar's Addon", 1, true))
    added = {}
    M.tooltipHook(tip, { id = LINEN })
    eq(#added, 0)
end)

----------------------------------------------------------------------------
test("panel: shows the list; only-when-needed hides it when all is well", function()
    gunnar({ shots = 80 })
    ns.Panel.Refresh()
    local list, show = ns.Panel.View()
    truthy(show)
    eq(list[1].id, "ammoLow")
    truthy(list[1].title:find("Almost out of bullets", 1, true))
    gunnar({ shots = 1600 })
    ns.db.char.panel.onlyWhenNeeded = true
    list, show = ns.Panel.View()
    eq(#list, 0)
    falsy(show)
    ns.db.char.panel.onlyWhenNeeded = false
    _, show = ns.Panel.View()
    truthy(show, "shows 'All set' otherwise")
end)

test("announce: chat line when ammo or mood gets worse, not on every update", function()
    gunnar({ shots = 1000 })
    ns.Announce()
    printed = {}
    gunnar({ shots = 300 })
    ns.Announce()
    truthy(printedHas("Low on bullets"))
    printed = {}
    ns.Announce()
    eq(#printed, 0, "no repeat")
    withPet({ happiness = 3 })
    M.Put(0, 4, JERKY, 10)
    ns.Announce()
    withPet({ happiness = 2 })
    M.Put(0, 4, JERKY, 10)
    ns.Announce()
    truthy(printedHas("Snarl is now content. Feed it Tough Jerky."))
end)

test("every screen renders: Gunnar today, bow mismatch, pet, merchant, wand", function()
    gunnar()
    renderAll("gunnar")
    truthy(textHas("Gunnar"), "About names Gunnar")
    gunnar({ weapon = BOW, shots = 50 })
    renderAll("mismatch")
    gunnar()
    withPet({ happiness = 1 })
    M.Put(0, 4, JERKY, 3)
    ns.Protect.Lock(LINEN, true)
    renderAll("pet")
    ns.Protect.Lock(LINEN, false)
    gunnar({ weapon = WAND })
    renderAll("wand")
    gunnar()
    S.inventory[18] = nil
    S.inventory[0] = nil
    renderAll("nothing equipped")
end)

test("slash commands", function()
    gunnar()
    printed = {}
    SlashCmdList.GUNNARSADDON("protect " .. M.Link(LINEN))
    truthy(ns.db.char.protect.items[LINEN])
    truthy(printedHas("Linen Cloth is now protected"))
    SlashCmdList.GUNNARSADDON("unprotect " .. M.Link(LINEN))
    eq(ns.db.char.protect.items[LINEN], nil)
    local was = ns.Features.On("panel")
    SlashCmdList.GUNNARSADDON("panel")
    eq(ns.Features.On("panel"), not was)
    SlashCmdList.GUNNARSADDON("panel")
    SlashCmdList.GUNNARSADDON("debug")
    truthy(printedHas("needs=bullet"))
    printed = {}
    SlashCmdList.GUNNARSADDON("nonsense")
    truthy(printedHas("/gunnar [home|ammo|pet"))
    SlashCmdList.GUNNARSADDON("about")
    SlashCmdList.GUNNARSADDON("")
end)

test("not a Hunter: no panel", function()
    gunnar()
    ns.isHunter = false
    local _, show = ns.Panel.View()
    falsy(show)
    ns.isHunter = true
end)

test("refuses to run outside WoW Forever", function()
    rawset(_G, "WOW_PROJECT_ID", 1)
    local other = M.LoadAddon("GunnarsAddon_Forever.toc", ".")
    truthy(other.disabled)
    rawset(_G, "WOW_PROJECT_ID", 18)
end)


-- v0.2.0: feature switches, migration, consumables, bars, reminders, Auto Shot.
require("v020")({
    M = M, S = S, ns = ns, test = test, eq = eq, truthy = truthy, falsy = falsy, textHas = textHas, renderAll = renderAll,
    gunnar = gunnar, withPet = withPet, printed = function() return printed end,
    items = { JERKY = JERKY, RIBS = RIBS, SHOT = SHOT, ARROW = ARROW, BOW = BOW, GUN = GUN, LINEN = LINEN },
})

io.write(("%d passed, %d failed\n"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
