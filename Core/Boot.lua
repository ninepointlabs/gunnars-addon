-- Events, slash commands, startup. Loaded last.
--
-- Event gating: EVENTS lists, per game event, the features that need it.
-- Boot.SyncEvents() registers an event only while at least one of those
-- features is on (CORE events stay registered: login and combat end, which
-- applies switches flipped in combat). A feature that's off gets no events.
local ADDON, ns = ...

local f = CreateFrame("Frame")
ns.EventFrame = f
local Boot = {}
ns.Boot = Boot

local CORE = "core"
Boot.EVENTS = {
    PLAYER_REGEN_ENABLED = { CORE },
    PLAYER_REGEN_DISABLED = { "ammo", "reminders", "consumables" },
    BAG_UPDATE_DELAYED = { "ammo", "petCare", "feedButton", "consumables", "panel" },
    PLAYER_EQUIPMENT_CHANGED = { "ammo", "protection", "consumables", "autoShot" },
    UNIT_INVENTORY_CHANGED = { "ammo", "consumables", "panel" },
    UNIT_PET = { "petCare", "feedButton", "consumables", "hunterBar", "reminders", "panel" },
    UNIT_HAPPINESS = { "petCare", "feedButton", "consumables", "panel" },
    PET_STABLE_UPDATE = { "petCare", "feedButton" },
    GET_ITEM_INFO_RECEIVED = { "ammo", "petCare", "consumables" },
    MERCHANT_SHOW = { "restock", "protection" },
    MERCHANT_UPDATE = { "restock", "protection" },
    MERCHANT_CLOSED = { "restock", "protection" },
    PLAYER_ENTERING_WORLD = { "ammo", "petCare", "feedButton", "consumables", "hunterBar", "reminders", "panel", "autoShot" },
    PLAYER_LEVEL_UP = { "trainer", "hunterBar", "consumables", "reminders", "ammo" },
    SPELLS_CHANGED = { "hunterBar", "consumables", "reminders" },
    UNIT_AURA = { "hunterBar", "reminders" },
    UNIT_SPELLCAST_SUCCEEDED = { "hunterBar", "reminders", "autoShot" },
    UNIT_SPELLCAST_FAILED_QUIET = { "autoShot" },
    PLAYER_SWING = { "autoShot" },
    START_AUTOREPEAT_SPELL = { "autoShot" },
    STOP_AUTOREPEAT_SPELL = { "autoShot" },
    PLAYER_TARGET_CHANGED = { "deadZone" },
    MINIMAP_UPDATE_TRACKING = { "hunterBar", "reminders" },
    QUEST_TURNED_IN = { "reminders" },
}
-- Events registered for a single unit.
Boot.UNIT_EVENTS = { UNIT_AURA = "player", UNIT_SPELLCAST_SUCCEEDED = "player", UNIT_SPELLCAST_FAILED_QUIET = "player",
    UNIT_INVENTORY_CHANGED = "player", UNIT_PET = "player" }

local registered = {}

local function wanted(event)
    for _, key in ipairs(Boot.EVENTS[event]) do
        if key == CORE or ns.Features.On(key) then return true end
    end
    return false
end

function Boot.SyncEvents()
    for event in pairs(Boot.EVENTS) do
        local want = wanted(event)
        if want and not registered[event] then
            local unit = Boot.UNIT_EVENTS[event]
            local ok
            if unit and f.RegisterUnitEvent then ok = pcall(f.RegisterUnitEvent, f, event, unit) else ok = pcall(f.RegisterEvent, f, event) end
            registered[event] = ok and true or nil
        elseif not want and registered[event] then
            pcall(f.UnregisterEvent, f, event)
            registered[event] = nil
        end
    end
end

function Boot.Registered(event) return registered[event] == true end

local SEVERITY = { ok = 0, none = 0, unknown = 0, low = 1, critical = 2, out = 3 }
local lastAmmoLevel, lastHappiness

-- Chat line when ammo or the pet's mood gets worse (not on every update).
local function Announce()
    if ns.Features.On("ammo") then
        local st = ns.Ammo.State()
        if st.needs then
            local sev = SEVERITY[st.level] or 0
            if lastAmmoLevel and sev > (SEVERITY[lastAmmoLevel] or 0) then
                local label = ns.Items.AMMO_LABEL[st.needs]
                if st.level == "out" then ns.Print("|cffff6666Out of " .. label .. ".|r")
                else ns.Print((st.level == "critical" and "|cffff6666Almost out of " or "|cffffc14dLow on ") .. label .. ":|r " .. ns.Ammo.Summary(st)) end
            end
            lastAmmoLevel = st.level
        end
    else
        lastAmmoLevel = nil
    end
    if ns.Features.On("petCare") then
        local pt = ns.Pet.State()
        if pt.has and pt.happiness then
            if lastHappiness and pt.happiness < lastHappiness then
                ns.Print(("%s is now %s.%s"):format(pt.name or "Your pet", (pt.happinessText or "?"):lower(),
                    pt.best and (" Feed it " .. (pt.best.name or "food") .. ".") or " You have no food it eats."))
            end
            lastHappiness = pt.happiness
        elseif not pt.has then
            lastHappiness = nil
        end
    else
        lastHappiness = nil
    end
end
ns.Announce = Announce

-- Secure bars (Feed Pet, Hunter bar, consumables): out of combat only.
function ns.RefreshBars()
    if InCombatLockdown() then
        pcall(ns.ConsumablesBar.Refresh) -- counts only
        return
    end
    pcall(ns.FeedButton.Refresh)
    pcall(ns.HunterBar.Refresh)
    pcall(ns.ConsumablesBar.Refresh)
end

-- Coalesce bursts of bag/inventory events into one refresh.
local pending
local function Refresh()
    if pending then return end
    pending = true
    C_Timer.After(0.4, function()
        pending = false
        pcall(Announce)
        pcall(ns.Panel.Refresh)
        ns.RefreshBars()
        if ns.Merchant.open then pcall(ns.MerchantCard.Refresh) end
        ns.UI.Refresh()
        ns.UI.UpdateMinimap()
    end)
end
ns.Refresh = Refresh

-- What switching a feature does right away (no /reload).
local APPLY = {
    feedButton = function() if not InCombatLockdown() then pcall(ns.FeedButton.Refresh) end end,
    hunterBar = function() pcall(ns.HunterBar.Refresh) end,
    consumables = function() pcall(ns.ConsumablesBar.Refresh) end,
    autoShot = function() pcall(ns.AutoShot.LearnSpeed) pcall(ns.AutoShot.Refresh) end,
    deadZone = function() pcall(ns.AutoShot.Refresh) end,
    panel = function() pcall(ns.Panel.Refresh) end,
    restock = function() pcall(ns.MerchantCard.Refresh) end,
    protection = function() if not ns.Features.On("protection") then pcall(ns.Protect.ApplyCleanUpFlag, false) else pcall(ns.Protect.ApplyCleanUpFlag) end end,
    minimap = function() ns.UI.MinimapButton() end,
    reminders = function() pcall(ns.Hunter.ReadAspect) end,
    trainer = function() if ns.Features.On("trainer") then ns.db.char.lastLevel = UnitLevel("player") end end,
}
ns.On("FEATURE_CHANGED", function(key)
    Boot.SyncEvents()
    if APPLY[key] then pcall(APPLY[key]) end
    Refresh()
    ns.UI.RefreshNav()
    ns.UI.Refresh()
end)

local function WhatsNewLine()
    local g, ch = ns.db.global, ns.db.char
    local latest = ns.Data.WhatsNew[1].version
    if g.seenVersion == latest then return end
    g.seenVersion = latest
    if ch.upgradedFrom then
        ns.Print(("Version %s: now the full Hunter companion. Everything you had stays the same; the new Hunter bar, consumables bar, dead zone warning, reminders and trainer note start off. Turn them on in /gunnar settings (Features)."):format(latest))
    end
end
Boot.WhatsNewLine = WhatsNewLine

local function OnLogin()
    if ns.disabled then
        ns.Print(("This addon is for WoW Forever only (needs WOW_PROJECT_ID %d, this client reports %s). It will stay off."):format(
            ns.FOREVER_PROJECT_ID, tostring(WOW_PROJECT_ID)))
        return
    end
    GunnarsAddonDB, GunnarsAddonCharDB = ns.DB.Init(GunnarsAddonDB, GunnarsAddonCharDB)
    local _, class = UnitClass("player")
    ns.isHunter = (class == "HUNTER")
    ns.db.char.lastLevel = ns.db.char.lastLevel or UnitLevel("player")

    ns.UI.MinimapButton()
    ns.UI.RegisterSettings()
    ns.Protect.Install()
    Boot.SyncEvents()

    if not ns.isHunter then
        ns.Print("You're not a Hunter, so the panel, bars and warnings stay off. /gunnar opens the window.")
    end
    C_Timer.After(3, function()
        pcall(ns.Hunter.ReadAspect)
        pcall(ns.AutoShot.LearnSpeed)
        pcall(Announce)
        pcall(ns.Panel.Refresh)
        ns.RefreshBars()
        pcall(ns.AutoShot.Refresh)
        pcall(WhatsNewLine)
        ns.UI.UpdateMinimap()
    end)
end

f:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        if ... == ADDON then f:UnregisterEvent("ADDON_LOADED") end
        return
    end
    if event == "PLAYER_LOGIN" then
        OnLogin()
        return
    end
    if ns.disabled or not ns.db then return end
    local F = ns.Features
    if event == "PLAYER_REGEN_DISABLED" then
        if F.On("ammo") then ns.Ammo.FightStart() end
        pcall(ns.Hunter.CombatStartCheck)
    elseif event == "PLAYER_REGEN_ENABLED" then
        F.ApplyPending()
        if F.On("ammo") then
            local rec = ns.Ammo.FightEnd()
            if rec then ns.Debug(("fight: %d shots in %d s"):format(rec.shots, rec.secs)) end
        end
        pcall(ns.HunterBar.AfterCombat)
        pcall(ns.ConsumablesBar.AfterCombat)
        pcall(ns.Hunter.ReadAspect)
        if F.On("autoShot") then pcall(ns.AutoShot.LearnSpeed) end
        Refresh()
    elseif event == "UNIT_INVENTORY_CHANGED" or event == "UNIT_PET" then
        local unit = ...
        if unit == "player" then Refresh() end
    elseif event == "UNIT_HAPPINESS" then
        local unit = ...
        if unit == "pet" or unit == nil then Refresh() end
    elseif event == "UNIT_AURA" then
        if not InCombatLockdown() then
            local before = ns.Hunter.aspect
            if ns.Hunter.ReadAspect() ~= before then Refresh() end
        end
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" or event == "UNIT_SPELLCAST_FAILED_QUIET" then
        local unit, _, spellID = ...
        if unit ~= "player" then return end
        if F.On("autoShot") then pcall(ns.AutoShot.OnSpellcast, event, unit, nil, spellID) end
        if event == "UNIT_SPELLCAST_SUCCEEDED" and (F.On("hunterBar") or F.On("reminders")) then
            if ns.Hunter.OnOwnCast(spellID) and not InCombatLockdown() then Refresh() end
        end
    elseif event == "PLAYER_SWING" then
        pcall(ns.AutoShot.OnSwing, ...)
    elseif event == "START_AUTOREPEAT_SPELL" then
        pcall(ns.AutoShot.OnAutoRepeat, true)
    elseif event == "STOP_AUTOREPEAT_SPELL" then
        pcall(ns.AutoShot.OnAutoRepeat, false)
    elseif event == "PLAYER_TARGET_CHANGED" then
        pcall(ns.AutoShot.Refresh)
    elseif event == "PLAYER_LEVEL_UP" then
        local level = ...
        pcall(ns.Hunter.TrainerNote, tonumber(level) or UnitLevel("player"))
        Refresh()
    elseif event == "MERCHANT_SHOW" then
        ns.Merchant.open = true
        ns.Protect.SnapshotBuyback()
        pcall(ns.MerchantCard.Refresh)
    elseif event == "MERCHANT_UPDATE" then
        pcall(ns.Protect.CheckBuyback)
        Refresh()
    elseif event == "MERCHANT_CLOSED" then
        ns.Merchant.open = false
        ns.MerchantCard.Hide()
    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
        if F.On("protection") and ns.db.char.protect.ignoreQuiverInCleanUp then pcall(ns.Protect.ApplyCleanUpFlag, true) end
        if F.On("autoShot") and not InCombatLockdown() then pcall(ns.AutoShot.LearnSpeed) end
        Refresh()
    else
        Refresh()
    end
end)
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")

ns.On("SUPPLIES_CHANGED", Refresh)
ns.On("PROTECTION_CHANGED", Refresh)
ns.On("MERCHANT_SETTINGS", function() pcall(ns.MerchantCard.Refresh) end)
ns.On("PANEL_TOGGLE", function() ns.Panel.Refresh() end)
ns.On("PANEL_RESET", function() ns.Panel.Place() end)
ns.On("BARS_CHANGED", function() ns.RefreshBars() end)

local function linkID(arg)
    return tonumber((arg or ""):match("item:(%d+)")) or tonumber((arg or ""):match("^%s*(%d+)%s*$"))
end

-- /gunnar debug: what the addon reads right now (for the in-game API checks).
local function Debug()
    local st = ns.Ammo.State()
    ns.Print("Debug:")
    print(("  usesAmmo=%s weapon=%s (%s) needs=%s"):format(tostring(st.usesAmmo), tostring(st.weapon and st.weapon.id),
        tostring(st.weapon and st.weapon.kind), tostring(st.needs)))
    if st.ammo then
        local t = ns.Items.Instant(st.ammo.id)
        print(("  ammo=%d %s class=%s subclass=%s kind=%s count=%s"):format(st.ammo.id, tostring(st.ammo.name), tostring(t and t.classID),
            tostring(t and t.subclassID), tostring(st.ammo.kind), tostring(st.count)))
    else
        print("  ammo slot empty")
    end
    for _, h in ipairs(st.holders) do print(("  holder bag %d: %s, %d slots, %s"):format(h.bag, tostring(h.name), h.slots, h.kind)) end
    print(("  rate=%s shots/min over %s s, %d fights logged"):format(tostring(st.rate and math.floor(st.rate)), tostring(st.loggedSecs), #ns.db.char.ammo.fights))
    local pt = ns.Pet.State()
    print(("  pet=%s happiness=%s dmg=%s loyaltyRate=%s food=%s best=%s"):format(tostring(pt.has), tostring(pt.happiness), tostring(pt.damagePct),
        tostring(pt.loyaltyRate), tostring(pt.foodCount), tostring(pt.best and pt.best.name)))
    print(("  aspect=%s combatAspect=%s tracking=%s autoShotSpeed=%s band=%s swingEvent=%s"):format(tostring(ns.Hunter.ReadAspect()),
        tostring(ns.Hunter.CombatAspect()), tostring(ns.Hunter.ActiveTracking()), tostring(ns.AutoShot.KnownSpeed()),
        tostring(ns.AutoShot.Band()), tostring(ns.AutoShot.state.swingEvent)))
    local on = {}
    for _, d in ipairs(ns.Features.LIST) do if ns.Features.On(d.key) then table.insert(on, d.key) end end
    print("  features on: " .. table.concat(on, ", "))
end

local function Slash(msg)
    if ns.disabled then
        ns.Print("Disabled: WoW Forever only.")
        return
    end
    msg = (msg or ""):match("^%s*(.-)%s*$")
    local cmd, arg = msg:match("^(%S*)%s*(.*)$")
    cmd = cmd:lower()
    local screens = { home = "home", ammo = "ammo", pet = "pet", food = "pet", protection = "protection", settings = "settings",
        options = "settings", config = "settings", about = "about", warnings = "warnings", merchant = "merchant", quiver = "ammo",
        features = "features", learn = "learn", guide = "learn", guides = "learn", specs = "learn", news = "news", new = "news" }
    if cmd == "" then
        ns.UI.Toggle()
    elseif cmd == "protect" or cmd == "unprotect" or cmd == "lock" or cmd == "unlock" then
        local id = linkID(arg)
        if not id then ns.Print("Usage: /gunnar " .. cmd .. " <shift-click an item>") return end
        local on = (cmd == "protect" or cmd == "lock")
        ns.Protect.Lock(id, on)
        local info = ns.Items.Info(id)
        ns.Print((info and info.name or ("item " .. id)) .. (on and " is now protected." or " is no longer locked by you."))
    elseif cmd == "panel" then
        ns.Features.Set("panel", not ns.Features.On("panel"))
        ns.Print("Needs attention panel " .. (ns.Features.On("panel") and "shown." or "hidden."))
    elseif cmd == "feed" then
        if InCombatLockdown() then ns.Print("Out of combat only.") return end
        ns.FeedButton.ResetPosition()
        ns.Print("Feed Pet button moved back to its default spot.")
    elseif cmd == "bars" then
        if InCombatLockdown() then ns.Print("Out of combat only.") return end
        ns.HunterBar.bar:ResetPosition()
        ns.ConsumablesBar.bar:ResetPosition()
        ns.db.char.autoShot.point = nil
        ns.AutoShot.Place()
        ns.Print("Hunter bar, consumables bar and Auto Shot bar moved back to their default spots.")
    elseif cmd == "reset-usage" then
        ns.Ammo.ResetUsage()
        ns.Print("Ammo usage history cleared.")
    elseif cmd == "debug" then
        Debug()
    elseif screens[cmd] then
        ns.UI.Open(screens[cmd])
    else
        ns.Print("/gunnar [home|ammo|pet|learn|protection|settings|features|about] · /gunnar protect|unprotect <item> · /gunnar panel · /gunnar feed · /gunnar bars (reset positions) · /gunnar reset-usage · /gunnar debug")
    end
end

SLASH_GUNNARSADDON1 = "/gunnar"
SLASH_GUNNARSADDON2 = "/hunter"
SlashCmdList.GUNNARSADDON = Slash
