-- v0.2.0 tests: feature switches, migration, consumables, Hunter bar, reminders,
-- trainer, Auto Shot and dead zone. Loaded by tests/run.lua with its helpers.
return function(T)
    local M, S, ns, test, eq, truthy, falsy, textHas, renderAll = T.M, T.S, T.ns, T.test, T.eq, T.truthy, T.falsy, T.textHas, T.renderAll
    local gunnar, withPet, I = T.gunnar, T.withPet, T.items
    local F = ns.Features

    local function registered(ev) return ns.EventFrame:IsEventRegistered(ev) end
    local function capture(fn)
        local before = #T.printed()
        fn()
        local out = {}
        for i = before + 1, #T.printed() do table.insert(out, T.printed()[i]) end
        return table.concat(out, "\n")
    end
    local function know(...) for _, n in ipairs({ ... }) do S.spells[n] = true end end

    -- Consumable fixtures (ids from Data/Hunter.lua where known).
    local WATER = M.Item(159, { name = "Refreshing Spring Water", classID = 0, subclassID = 5, stack = 20 })
    local MILK = M.Item(1179, { name = "Ice Cold Milk", classID = 0, subclassID = 5, stack = 20, minLevel = 5 })
    local HAUNCH = M.Item(2287, { name = "Haunch of Meat", classID = 0, subclassID = 5, stack = 20, minLevel = 5 })
    local MUTTON = M.Item(3770, { name = "Mutton Chop", classID = 0, subclassID = 5, stack = 20, minLevel = 15 })
    local LINENB = M.Item(1251, { name = "Linen Bandage", classID = 0, subclassID = 7, stack = 20 })
    local WOOLB = M.Item(3530, { name = "Wool Bandage", classID = 0, subclassID = 7, stack = 20 })
    local MINORHP = M.Item(118, { name = "Minor Healing Potion", classID = 0, subclassID = 1, stack = 5 })
    local LESSERHP = M.Item(858, { name = "Lesser Healing Potion", classID = 0, subclassID = 1, stack = 5, minLevel = 3 })
    local DISCOLORED = M.Item(4596, { name = "Minor Discolored Healing Potion", classID = 0, subclassID = 1, stack = 5, minLevel = 5 })
    local MINORMP = M.Item(2455, { name = "Minor Mana Potion", classID = 0, subclassID = 1, stack = 5, minLevel = 5 })
    local ODDDRINK = M.Item(90001, { name = "Mystery Brew", classID = 0, subclassID = 5, stack = 20, minLevel = 1 })
    local SHARP = M.Item(2515, { name = "Sharp Arrow", classID = 6, subclassID = 2, subType = "Arrow", stack = 200 })
    local HEAVY = M.Item(2519, { name = "Heavy Shot", classID = 6, subclassID = 3, subType = "Bullet", stack = 200 })
    local SOLID = M.Item(3033, { name = "Solid Shot", classID = 6, subclassID = 3, subType = "Bullet", stack = 200 })

    -- A level 20 Gunnar with a pet, food, spells, tracking and a hostile target in the dead zone.
    local function rich()
        gunnar({ shots = 80 })
        S.level = 20
        withPet({ happiness = 2 })
        M.Put(0, 3, I.JERKY, 10)
        M.Put(0, 4, HAUNCH, 5)
        M.Put(0, 5, WATER, 6)
        M.Put(0, 6, LINENB, 4)
        M.Put(0, 7, MINORHP, 2)
        know("Aspect of the Monkey", "Aspect of the Hawk", "Aspect of the Cheetah", "Hunter's Mark", "Call Pet", "Revive Pet",
            "Mend Pet", "Feed Pet", "Tame Beast", "Track Beasts", "Track Humanoids", "Raptor Strike", "Wing Clip")
        S.tracking = { { name = "Track Beasts", active = false }, { name = "Track Humanoids", active = false } }
        S.target = { hostile = true, ranged = false, melee = false, near = true }
        ns.Hunter.aspect = nil
        ns.db.char.lastLevel = 20
    end

    ----------------------------------------------------------------------------
    test("features: every switch listed in Settings with a description; unknown keys are errors", function()
        M.texts = {}
        ns.UI.Open("settings", "Features")
        for _, d in ipairs(F.LIST) do
            truthy(textHas(d.label), "switch for " .. d.key)
            truthy(d.desc and #d.desc > 20, "description for " .. d.key)
            falsy(d.desc:find("\226\128\148", 1, true), "no em dash in " .. d.key)
        end
        eq(pcall(F.On, "nope"), false)
    end)

    test("fresh character: defaults (Auto Shot bar off, everything else on)", function()
        local _, ch = ns.DB.Init({}, {})
        for _, d in ipairs(F.LIST) do
            eq(ch.features[d.key], d.key ~= "autoShot", d.key)
        end
        eq(ch.schema, 2)
        falsy(ch.upgradedFrom)
        local _, ch2 = ns.DB.Init({ minimap = { hide = true }, tooltip = { enabled = false } }, {})
        eq(ch2.features.minimap, false, "new character follows the account's minimap choice")
        eq(ch2.features.tooltips, false)
        GunnarsAddonDB, GunnarsAddonCharDB = ns.DB.Init(GunnarsAddonDB, GunnarsAddonCharDB)
    end)

    test("migration: v0.1.0 saved data keeps every setting and all data", function()
        local acct = { schema = 1, minimap = { angle = 33, hide = true }, tooltip = { enabled = false }, debug = false }
        local char = {
            schema = 1,
            ammo = { warn = true, lowShots = 600, criticalShots = 150, lowMinutes = 15, mismatch = false,
                fights = { { shots = 60, secs = 30 }, { shots = 90, secs = 45 } } },
            pet = { warn = false, lowFood = 15, keepBuffFood = false, keepCookingMeat = true, feedButton = false },
            merchant = { nudge = true, oneClick = true, foodTarget = 40 },
            protect = { ammo = true, quiver = false, petFood = true, sellGuard = false, deleteGuard = true,
                ignoreQuiverInCleanUp = true, items = { [2589] = true } },
            panel = { enabled = false, onlyWhenNeeded = true, point = { "TOP", "TOP", 5, -9 }, locked = true },
            window = { tab = "pet" },
            feedBar = { point = { "CENTER", "CENTER", 1, 2 } },
        }
        local a, ch = ns.DB.Init(acct, char)
        local f = ch.features
        -- old switches -> features
        eq(f.ammo, true) eq(f.petCare, false) eq(f.feedButton, false) eq(f.restock, true) eq(f.panel, false)
        eq(f.tooltips, false) eq(f.minimap, false) eq(f.protection, true)
        -- new features that add frames or chat lines start off; the guide screen is on
        eq(f.hunterBar, false) eq(f.consumables, false) eq(f.deadZone, false) eq(f.autoShot, false)
        eq(f.reminders, false) eq(f.trainer, false) eq(f.guides, true)
        -- data and options kept
        eq(ch.ammo.lowShots, 600) eq(ch.ammo.criticalShots, 150) eq(ch.ammo.lowMinutes, 15) eq(ch.ammo.mismatch, false)
        eq(#ch.ammo.fights, 2) eq(ch.ammo.fights[2].shots, 90)
        eq(ch.pet.lowFood, 15) eq(ch.pet.keepBuffFood, false) eq(ch.pet.keepCookingMeat, true)
        eq(ch.merchant.oneClick, true) eq(ch.merchant.foodTarget, 40)
        eq(ch.protect.quiver, false) eq(ch.protect.sellGuard, false) eq(ch.protect.ignoreQuiverInCleanUp, true)
        truthy(ch.protect.items[2589])
        eq(ch.panel.onlyWhenNeeded, true) eq(ch.panel.locked, true) eq(ch.panel.point[3], 5)
        eq(ch.window.tab, "pet") eq(ch.feedBar.point[4], 2)
        eq(a.minimap.angle, 33)
        -- old keys gone, schema bumped, new tables filled
        eq(ch.ammo.warn, nil) eq(ch.pet.warn, nil) eq(ch.pet.feedButton, nil) eq(ch.merchant.nudge, nil) eq(ch.panel.enabled, nil)
        eq(ch.schema, 2) eq(ch.upgradedFrom, "0.1.0")
        truthy(ch.hunterBar.show.aspect) truthy(ch.consumables.show.food)
        -- running it again changes nothing
        f.hunterBar = true
        local _, again = ns.DB.Init(a, ch)
        eq(again.features.hunterBar, true, "second run keeps a choice made after migrating")
        eq(again.ammo.lowShots, 600)
        GunnarsAddonDB, GunnarsAddonCharDB = ns.DB.Init(GunnarsAddonDB, GunnarsAddonCharDB)
    end)

    test("migration: v0.1.0 defaults (nothing saved but schema) keep everything on", function()
        local _, ch = ns.DB.Init({}, { schema = 1, ammo = { fights = {} } })
        for _, k in ipairs({ "ammo", "petCare", "feedButton", "restock", "panel", "tooltips", "minimap", "protection", "guides" }) do
            eq(ch.features[k], true, k)
        end
        GunnarsAddonDB, GunnarsAddonCharDB = ns.DB.Init(GunnarsAddonDB, GunnarsAddonCharDB)
    end)

    test("upgrade login: one What's new line, once", function()
        ns.db.char.upgradedFrom = "0.1.0"
        ns.db.global.seenVersion = nil
        local out = capture(function() ns.Boot.WhatsNewLine() end)
        truthy(out:find("full Hunter companion", 1, true))
        out = capture(function() ns.Boot.WhatsNewLine() end)
        eq(out, "")
        ns.db.char.upgradedFrom = nil
    end)

    ----------------------------------------------------------------------------
    test("consumables: best usable item per kind from mocked bags", function()
        gunnar()
        S.level = 6
        M.Put(0, 1, WATER, 5)
        M.Put(0, 2, MILK, 3)            -- level 5 drink beats level 1
        M.Put(0, 3, I.JERKY, 7)
        M.Put(0, 4, HAUNCH, 2)          -- level 5 food beats level 1
        M.Put(0, 5, MUTTON, 4)          -- level 15: too high at 6
        M.Put(0, 6, I.RIBS, 3)          -- buff food: not on the plain food button
        S.tooltips["0:6"] = { "Beer Basted Boar Ribs", "Use: Restores 61 health. If you spend at least 10 seconds eating you will become well fed." }
        M.Put(0, 7, LINENB, 3)
        M.Put(0, 8, WOOLB, 2)           -- needs First Aid 50: red line, skipped
        S.tooltips["0:8"] = { "Wool Bandage", { "Requires First Aid (50)", color = { r = 1, g = 0.13, b = 0.13 } } }
        M.Put(0, 9, MINORHP, 2)
        M.Put(0, 10, LESSERHP, 1)       -- level 3 potion beats level 1
        M.Put(0, 11, DISCOLORED, 4)     -- Forever's backlash potion: never used
        M.Put(0, 12, MINORMP, 1)
        M.Put(0, 13, ODDDRINK, 1)       -- unknown item: kind from its tooltip
        S.tooltips["0:13"] = { "Mystery Brew", "Use: Restores 151 mana over 18 sec. Must remain seated while drinking." }
        local scan = ns.Consumables.Scan()
        eq(scan.drink.best.id, MILK)
        eq(scan.drink.count, 9, "milk, water and the mystery brew")
        eq(scan.food.best.id, HAUNCH)
        eq(scan.food.count, 9, "jerky + haunch; mutton too high, ribs kept")
        eq(scan.bandage.best.id, LINENB)
        eq(scan.bandage.count, 3, "wool bandage skipped (skill too low)")
        eq(scan.health.best.id, LESSERHP)
        eq(scan.health.count, 3, "discolored potion never counted")
        eq(scan.mana.best.id, MINORMP)
        eq(ns.Consumables.UseMacro(scan.food.best), "/use 0 4")
        S.level = 15
        eq(ns.Consumables.Scan().food.best.id, MUTTON, "usable at 15")
    end)

    test("consumables bar: cells use exactly the shown stack; ammo and pet food share their logic", function()
        rich()
        F.Set("consumables", true)
        ns.ConsumablesBar.Refresh()
        local shown = ns.ConsumablesBar.Shown()
        eq(shown.food.macros[""], "/use 0 4", "Haunch of Meat (level 5) over Tough Jerky")
        eq(shown.drink.macros[""], "/use 0 5")
        eq(shown.bandage.macros[""], "/use 0 6")
        eq(shown.health.macros[""], "/use 0 7")
        eq(shown.mana, nil, "no mana potion carried")
        local pt = ns.Pet.State()
        eq(shown.petFood.macros[""], ns.Pet.FeedMacro(pt.best), "same food and macro as the Feed Pet button")
        eq(shown.ammo.macros[""], nil, "ammo is equipped: the cell only shows the count")
        eq(shown.ammo.count, 80)
        local b = _G.GunnarsConsumablesBar_food
        eq(b:GetAttribute("type"), "macro")
        eq(b:GetAttribute("macrotext"), "/use 0 4")
        -- wrong ammo equipped, right ammo in bags: the cell equips it
        S.inventory[18] = I.BOW
        M.Put(0, 9, I.ARROW, 200)
        ns.ConsumablesBar.Refresh()
        eq(ns.ConsumablesBar.Shown().ammo.macros[""], "/use 0 9")
        -- in combat: nothing re-aims
        S.combat = true
        M.Clear(0, 4)
        ns.ConsumablesBar.Refresh()
        eq(b:GetAttribute("macrotext"), "/use 0 4", "frozen in combat")
        S.combat = false
        M.Fire("PLAYER_REGEN_ENABLED")
        eq(b:GetAttribute("macrotext"), "/use 0 3", "after combat: Tough Jerky")
        M.RunTimers()
        ns.ConsumablesBar.Refresh()
    end)

    ----------------------------------------------------------------------------
    test("Hunter bar: aspect, mark, pet and tracking from the spells you know", function()
        rich()
        F.Set("hunterBar", true)
        ns.HunterBar.Refresh()
        local s = ns.HunterBar.Shown()
        eq(s.aspect.macros["1"], "/cast Aspect of the Hawk")
        eq(s.aspect.macros["2"], "/cast Aspect of the Cheetah")
        eq(s.aspect.macros["3"], "/cast Aspect of the Monkey")
        eq(s.mark.macros[""], "/cast [@target,harm,nodead] Hunter's Mark")
        eq(s.pet.macros[""], "/cast [@pet,dead] Revive Pet; [nopet] Call Pet; Mend Pet")
        eq(s.tracking.macros["1"], "/cast Track Beasts")
        eq(s.tracking.macros["2"], "/cast Track Humanoids")
        eq(_G.GunnarsHunterBar_pet:GetAttribute("macrotext"), "/cast [@pet,dead] Revive Pet; [nopet] Call Pet; Mend Pet")
        ns.db.char.hunterBar.tracking = "Track Humanoids"
        ns.HunterBar.Refresh()
        eq(ns.HunterBar.Shown().tracking.macros["1"], "/cast Track Humanoids")
        eq(ns.HunterBar.Shown().tracking.macros["2"], "/cast Track Beasts")
        ns.db.char.hunterBar.tracking = nil
        -- level 6: Monkey only, no Cheetah, no pet spells yet
        S.spells = {}
        know("Aspect of the Monkey", "Hunter's Mark", "Track Beasts")
        ns.HunterBar.Refresh()
        s = ns.HunterBar.Shown()
        eq(s.aspect.macros["1"], "/cast Aspect of the Monkey")
        eq(s.aspect.macros["2"], nil)
        eq(s.pet, nil)
        eq(s.tracking.macros["2"], nil)
        -- in combat nothing changes
        know("Aspect of the Hawk")
        S.combat = true
        ns.HunterBar.Refresh()
        eq(_G.GunnarsHunterBar_aspect:GetAttribute("macrotext1"), "/cast Aspect of the Monkey")
        S.combat = false
        ns.HunterBar.AfterCombat()
        eq(_G.GunnarsHunterBar_aspect:GetAttribute("macrotext1"), "/cast Aspect of the Hawk")
    end)

    ----------------------------------------------------------------------------
    test("reminders: aspect, travel aspect in a fight, tracking, pet away, pet quest", function()
        rich()
        F.Set("reminders", true)
        local ids = {}
        for _, e in ipairs(ns.Hunter.Reminders()) do ids[e.id] = e end
        truthy(ids.noAspect, "no aspect on")
        truthy(ids.noTracking)
        falsy(ids.petAway, "pet is out")
        S.auras["Aspect of the Cheetah"] = true
        ids = {}
        for _, e in ipairs(ns.Hunter.Reminders()) do ids[e.id] = e end
        truthy(ids.travelAspect)
        falsy(ids.noAspect)
        local out = capture(function() M.Fire("PLAYER_REGEN_DISABLED") end)
        truthy(out:find("Aspect of the Cheetah is on in a fight", 1, true), "chat line when a fight starts")
        S.combat = true
        eq(#ns.Hunter.Reminders(), 0, "nothing in combat")
        -- own cast in combat updates the known aspect even with auras hidden
        M.InstallSecrets()
        S.aurasSecret = true
        M.SPELL_NAMES[13165] = "Aspect of the Hawk"
        M.Fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-1", 13165)
        eq(ns.Hunter.aspect, "Aspect of the Hawk")
        eq(ns.Hunter.ReadAspect(), "Aspect of the Hawk", "hidden auras keep the last known aspect")
        M.RemoveSecrets()
        S.aurasSecret = false
        S.combat = false
        M.RunTimers()
        S.auras = { ["Aspect of the Hawk"] = true }
        S.tracking[1].active = true
        S.pet = nil
        ids = {}
        for _, e in ipairs(ns.Hunter.Reminders()) do ids[e.id] = e end
        falsy(ids.noAspect) falsy(ids.noTracking)
        truthy(ids.petAway, "Call Pet known, no pet")
        S.mounted = true
        ids = {}
        for _, e in ipairs(ns.Hunter.Reminders()) do ids[e.id] = e end
        falsy(ids.petAway, "not while mounted")
        S.mounted = false
        -- pet quest steps (Dwarf), before Tame Beast is known
        S.spells["Tame Beast"], S.spells["Call Pet"] = nil, nil
        S.level = 10
        local step = ns.Hunter.PetQuestStep()
        eq(step.index, 1)
        truthy(step.text:find("Large Crag Boar", 1, true))
        truthy(step.text:find("Grif Wildheart", 1, true))
        S.quests[6064] = true
        truthy(ns.Hunter.PetQuestStep().text:find("Snow Leopard", 1, true))
        S.quests[6084], S.quests[6085] = true, true
        eq(ns.Hunter.PetQuestStep().index, 4, "after three tames: last step")
        know("Tame Beast", "Call Pet")
        truthy(ns.Hunter.PetQuestStep().text:find("Belia Thundergranite", 1, true), "Training the Beast left")
        S.quests[6086] = true
        eq(ns.Hunter.PetQuestStep(), nil, "chain done")
        S.level = 9
        S.spells = {}
        eq(ns.Hunter.PetQuestStep(), nil, "not before 10")
        S.race = "Night Elf"
        S.level = 10
        truthy(ns.Hunter.PetQuestStep().text:find("Webwood Lurker", 1, true), "Night Elf chain")
        S.race = "Dwarf"
        S.quests = {}
    end)

    test("trainer note at level up lists the new spells you don't know", function()
        rich()
        F.Set("trainer", true)
        ns.db.char.lastLevel = 21
        S.level = 22
        local out = capture(function() M.Fire("PLAYER_LEVEL_UP", 22) end)
        truthy(out:find("Scorpid Sting", 1, true), out)
        eq(ns.db.char.lastLevel, 22)
        know("Track Hidden", "Beast Lore")
        out = capture(function() M.Fire("PLAYER_LEVEL_UP", 24) end)
        eq(out, "", "nothing new that you don't know")
        M.RunTimers()
    end)

    ----------------------------------------------------------------------------
    test("ammo: better tier and bigger quiver for your level; merchant picks the best tier", function()
        gunnar({ shots = 1200 })
        S.level = 12
        local ids = {}
        for _, e in ipairs(ns.Attention.List(nil, { has = false }, true)) do ids[e.id] = e end
        truthy(ids.ammoTier and ids.ammoTier.title:find("Heavy Shot", 1, true), "Light Shot at 12: Heavy Shot is better")
        truthy(ids.holderTier and ids.holderTier.title:find("Medium Shot Pouch", 1, true), "8 slots at 12: Medium Shot Pouch")
        S.level = 8
        ids = {}
        for _, e in ipairs(ns.Attention.List(nil, { has = false }, true)) do ids[e.id] = e end
        falsy(ids.ammoTier) falsy(ids.holderTier)
        S.level = 12
        S.merchant = {
            { id = I.SHOT, price = 10, stackCount = 200 },
            { id = HEAVY, price = 50, stackCount = 200 },
            { id = SOLID, price = 300, stackCount = 200 }, -- level 25: too high at 12
        }
        M.Fire("MERCHANT_SHOW")
        local sg = ns.Merchant.Suggest()
        eq(sg.ammo.item.id, HEAVY, "best tier you can use, not the cheapest")
        eq(#sg.ammoItems, 2, "Solid Shot left out at 12")
        M.Fire("MERCHANT_CLOSED")
        S.merchant = nil
    end)

    ----------------------------------------------------------------------------
    test("Auto Shot bar: PLAYER_SWING drives it; stand-still window; moving; learned speed", function()
        rich()
        S.target = nil
        F.Set("autoShot", true)
        S.time = 100
        eq(ns.AutoShot.LearnSpeed(), 2.0)
        M.Fire("START_AUTOREPEAT_SPELL")
        local v = ns.AutoShot.View(100)
        truthy(v.show and v.bar)
        M.Fire("PLAYER_SWING", 2.5, 2)
        v = ns.AutoShot.View(101)
        eq(v.fill, 0.4)
        falsy(v.still)
        v = ns.AutoShot.View(102.2)
        truthy(v.still, "last half second: stand still")
        eq(v.text, "Stand still")
        M.Fire("UNIT_SPELLCAST_FAILED_QUIET", "player", "x", 75)
        eq(ns.AutoShot.View(102.3).text, "Moving: shot waits")
        M.Fire("PLAYER_SWING", 1.9, 1) -- melee swing: ignored
        eq(ns.AutoShot.state.dur, 2.5)
        -- a hidden duration falls back to the speed learned out of combat
        M.InstallSecrets()
        M.Fire("PLAYER_SWING", M.SECRET, 2)
        eq(ns.AutoShot.state.dur, 2.0)
        M.RemoveSecrets()
        S.combat = true
        M.InstallSecrets()
        eq(ns.AutoShot.LearnSpeed(), nil, "never learned in combat")
        M.RemoveSecrets()
        S.combat = false
        truthy(_G.GunnarsAddonAutoShot:GetScript("OnUpdate"), "OnUpdate runs while Auto Shot is on")
        M.Fire("STOP_AUTOREPEAT_SPELL")
        eq(_G.GunnarsAddonAutoShot:GetScript("OnUpdate"), nil, "stopped: no OnUpdate")
        falsy(_G.GunnarsAddonAutoShot:IsShown())
        F.Set("autoShot", false)
    end)

    test("dead zone: bands from range checks, nothing when unreadable", function()
        rich()
        F.Set("deadZone", true)
        eq(ns.AutoShot.Band(), "dead", "too close to shoot, too far to hit")
        S.target.ranged = true
        eq(ns.AutoShot.Band(), "ranged")
        S.target.ranged, S.target.melee = false, true
        eq(ns.AutoShot.Band(), "melee")
        S.target.melee, S.target.near = false, false
        eq(ns.AutoShot.Band(), "far")
        S.target.ranged = nil
        eq(ns.AutoShot.Band(), nil, "unknown range: no guess")
        S.target = { hostile = false, ranged = true }
        eq(ns.AutoShot.Band(), nil, "friendly target")
        S.target = { hostile = true, ranged = false, melee = false, near = true }
        M.Fire("PLAYER_TARGET_CHANGED")
        truthy(_G.GunnarsAddonAutoShot:IsShown())
        eq(ns.AutoShot.View().band, "dead")
        S.target = nil
        M.Fire("PLAYER_TARGET_CHANGED")
        eq(_G.GunnarsAddonAutoShot:GetScript("OnUpdate"), nil, "no target: no OnUpdate")
    end)

    ----------------------------------------------------------------------------
    -- Per feature: what "off" must mean, checked on, off and on again.
    local CHECKS = {
        ammo = function(on)
            local ids = {}
            for _, e in ipairs(ns.Attention.List(nil, { has = false }, true)) do ids[e.id] = true end
            eq(ids.ammoLow == true, on, "ammo warning")
            eq(ns.UI.PanelEnabled("ammo"), on, "Ammo screen")
        end,
        restock = function(on)
            ns.Merchant.open = true
            S.merchant = { { id = I.SHOT, price = 10, stackCount = 200 } }
            ns.MerchantCard.Refresh()
            local card = _G.GunnarsAddonMerchantCard
            eq(card ~= nil and card:IsShown() or false, on, "restock card")
            ns.Merchant.open = false
            ns.MerchantCard.Hide()
            S.merchant = nil
        end,
        petCare = function(on)
            local ids = {}
            for _, e in ipairs(ns.Attention.List({}, nil, true)) do ids[e.id] = true end
            eq(ids.petContent == true, on, "pet warning")
            eq(registered("PET_STABLE_UPDATE"), on or F.On("feedButton"), "PET_STABLE_UPDATE")
        end,
        feedButton = function(on)
            ns.FeedButton.Refresh()
            local b = _G.GunnarsFeedPetButton
            eq(b ~= nil and b:IsShown() or false, on, "Feed Pet button")
        end,
        consumables = function(on)
            ns.ConsumablesBar.Refresh()
            eq(ns.ConsumablesBar.Shown().food ~= nil, on, "consumables bar")
            local h = ns.ConsumablesBar.bar.holder
            eq(h ~= nil and h:IsShown() or false, on, "consumables holder")
        end,
        hunterBar = function(on)
            ns.HunterBar.Refresh()
            eq(ns.HunterBar.Shown().aspect ~= nil, on, "Hunter bar")
            local h = ns.HunterBar.bar.holder
            eq(h ~= nil and h:IsShown() or false, on, "Hunter bar holder")
        end,
        deadZone = function(on)
            eq(registered("PLAYER_TARGET_CHANGED"), on, "PLAYER_TARGET_CHANGED")
            eq(ns.AutoShot.View().band ~= nil, on, "dead zone band")
        end,
        autoShot = function(on)
            eq(registered("PLAYER_SWING"), on, "PLAYER_SWING")
            eq(registered("START_AUTOREPEAT_SPELL"), on, "START_AUTOREPEAT_SPELL")
            ns.AutoShot.OnAutoRepeat(true)
            eq(ns.AutoShot.View().bar == true, on, "Auto Shot bar")
            ns.AutoShot.OnAutoRepeat(false)
        end,
        reminders = function(on)
            eq(#ns.Hunter.Reminders() > 0, on, "reminders")
            eq(registered("QUEST_TURNED_IN"), on, "QUEST_TURNED_IN")
        end,
        trainer = function(on)
            ns.db.char.lastLevel = 21
            local out = capture(function() M.Fire("PLAYER_LEVEL_UP", 22) end)
            eq(out:find("trainer", 1, true) ~= nil, on, "trainer note")
        end,
        guides = function(on)
            eq(ns.UI.PanelEnabled("learn"), on, "Learn screen")
        end,
        protection = function(on)
            eq(ns.Protect.Reason(I.SHOT) ~= nil, on, "ammo protected")
            eq(ns.UI.PanelEnabled("protection"), on, "Protection screen")
        end,
        tooltips = function(on)
            local added = 0
            local tip = setmetatable({ AddLine = function() added = added + 1 end }, { __index = GameTooltip })
            local real = GameTooltip
            rawset(_G, "GameTooltip", tip)
            M.tooltipHook(tip, { id = I.SHOT })
            rawset(_G, "GameTooltip", real)
            eq(added > 0, on, "tooltip line")
        end,
        panel = function(on)
            ns.Panel.Refresh()
            local p = _G.GunnarsAddonPanel
            eq(p ~= nil and p:IsShown() or false, on, "Needs attention panel")
        end,
        minimap = function(on)
            local b = _G.GunnarsAddonMinimapButton
            eq(b ~= nil and b:IsShown() or false, on, "minimap button")
        end,
    }

    test("every feature: off really off, on again works (no /reload)", function()
        rich()
        F.SetAll(true)
        M.RunTimers()
        for _, d in ipairs(F.LIST) do
            truthy(CHECKS[d.key], "a check for " .. d.key)
            S.level = 22
            CHECKS[d.key](true)
            F.Set(d.key, false)
            eq(F.On(d.key), false)
            CHECKS[d.key](false)
            F.Set(d.key, true)
            CHECKS[d.key](true)
        end
        M.RunTimers()
    end)

    test("everything off: only core events, no frames, no OnUpdate, no warnings or chat; every screen renders", function()
        rich()
        F.SetAll(false)
        M.RunTimers()
        for event, owners in pairs(ns.Boot.EVENTS) do
            local core = false
            for _, o in ipairs(owners) do if o == "core" then core = true end end
            eq(registered(event), core, event .. " registered only if core")
        end
        ns.RefreshBars()
        ns.Panel.Refresh()
        ns.AutoShot.Refresh()
        eq(next(ns.HunterBar.Shown()), nil, "Hunter bar empty")
        eq(next(ns.ConsumablesBar.Shown()), nil, "consumables bar empty")
        for _, name in ipairs({ "GunnarsAddonPanel", "GunnarsFeedPetButton", "GunnarsHunterBar", "GunnarsConsumablesBar", "GunnarsAddonAutoShot", "GunnarsAddonMinimapButton" }) do
            local fr = _G[name]
            if fr then falsy(fr:IsShown(), name .. " hidden") end
        end
        local as = _G.GunnarsAddonAutoShot
        if as then eq(as:GetScript("OnUpdate"), nil, "no OnUpdate") end
        eq(#ns.Attention.List(), 0, "no warnings or reminders")
        eq(ns.Protect.Reason(I.SHOT), nil, "nothing protected")
        local out = capture(function()
            ns.Announce()
            ns.Hunter.TrainerNote(23)
            ns.Hunter.CombatStartCheck()
            S.inventory[0] = I.SHOT
        end)
        eq(out, "", "nothing printed")
        local before = M.ActiveTickers()
        ns.RefreshBars()
        eq(M.ActiveTickers(), before, "no tickers")
        renderAll("all off")
        M.texts = {}
        ns.UI.Open("home")
        truthy(textHas("Every feature is switched off"), "Home explains")
        F.SetAll(true)
        M.RunTimers()
    end)

    test("login with every feature off: loads, registers only core events, back on without /reload", function()
        for _, d in ipairs(F.LIST) do GunnarsAddonCharDB.features[d.key] = false end
        M.Fire("PLAYER_LOGIN")
        M.RunTimers()
        for _, d in ipairs(F.LIST) do eq(F.On(d.key), false, d.key) end
        eq(registered("BAG_UPDATE_DELAYED"), false)
        eq(registered("MERCHANT_SHOW"), false)
        eq(registered("PLAYER_REGEN_ENABLED"), true, "core: apply switches after combat")
        renderAll("login all off")
        F.SetAll(true)
        eq(registered("BAG_UPDATE_DELAYED"), true, "back on without /reload")
        M.RunTimers()
    end)

    test("login with everything on: loads and every screen renders", function()
        rich()
        for _, d in ipairs(F.LIST) do GunnarsAddonCharDB.features[d.key] = true end
        M.Fire("PLAYER_LOGIN")
        M.RunTimers()
        for _, d in ipairs(F.LIST) do eq(F.On(d.key), true, d.key) end
        renderAll("login all on")
        truthy(next(ns.HunterBar.Shown()), "Hunter bar shown")
        truthy(next(ns.ConsumablesBar.Shown()), "consumables bar shown")
        F.Set("autoShot", false)
    end)

    test("secure features flipped in combat apply after combat", function()
        rich()
        F.SetAll(true)
        ns.RefreshBars()
        truthy(ns.HunterBar.Shown().aspect)
        S.combat = true
        eq(F.Set("hunterBar", false), "after combat")
        eq(F.On("hunterBar"), true, "still on in combat")
        eq(F.Shown("hunterBar"), false, "Settings shows the pending value")
        truthy(ns.HunterBar.Shown().aspect, "bar untouched in combat")
        eq(F.Set("guides", false), "applied", "non-button features apply at once")
        S.combat = false
        M.Fire("PLAYER_REGEN_ENABLED")
        eq(F.On("hunterBar"), false)
        eq(ns.HunterBar.Shown().aspect, nil, "applied after combat")
        F.SetAll(true)
        F.Set("autoShot", false)
        M.RunTimers()
    end)

    test("secret values: everything renders, nothing compared", function()
        rich()
        F.SetAll(true)
        M.InstallSecrets()
        S.secretAmmo = true
        S.aurasSecret = true
        eq(ns.Spells.PlayerAura("Aspect of the Hawk"), nil, "hidden aura is unknown")
        renderAll("secrets")
        ns.RefreshBars()
        M.RemoveSecrets()
        S.aurasSecret = false
        F.Set("autoShot", false)
        M.RunTimers()
    end)

    test("pet screen: loyalty and training points from C_PetInfo", function()
        rich()
        S.pet.loyaltyText = "Loyalty Level 3"
        S.pet.tp = { 40, 25 }
        local pt = ns.Pet.State()
        eq(pt.loyaltyText, "Loyalty Level 3")
        eq(pt.trainingPoints.free, 15)
        M.texts = {}
        ns.UI.Open("pet")
        truthy(textHas("Training points: 15 free of 40"))
        truthy(textHas("Your pet has training points to spend"))
    end)

    test("Learn screen: specs, pets, aspects, weapons, spells, class quests render with data", function()
        rich()
        M.texts = {}
        ns.UI.Open("learn", "Your specs")
        truthy(textHas("BEAST MASTERY")) truthy(textHas("MARKSMANSHIP")) truthy(textHas("SURVIVAL"))
        M.texts = {}
        ns.UI.Open("learn", "Class quests")
        truthy(textHas("Grif Wildheart"))
        M.texts = {}
        ns.UI.Open("learn", "Spells")
        truthy(textHas("WAITING AT YOUR TRAINER"), "spells up to 20 not known")
        M.texts = {}
        ns.UI.Open("settings", "What's new")
        truthy(textHas("full Hunter companion"))
    end)
end
