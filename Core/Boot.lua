-- Events, slash commands, startup. Loaded last.
local ADDON, ns = ...

local f = CreateFrame("Frame")
ns.EventFrame = f

local SEVERITY = { ok = 0, none = 0, unknown = 0, low = 1, critical = 2, out = 3 }
local lastAmmoLevel, lastHappiness

-- Chat line when ammo or the pet's mood gets worse (not on every update).
local function Announce()
    local st = ns.Ammo.State()
    if ns.db.char.ammo.warn and st.needs then
        local sev = SEVERITY[st.level] or 0
        if lastAmmoLevel and sev > (SEVERITY[lastAmmoLevel] or 0) then
            local label = ns.Items.AMMO_LABEL[st.needs]
            if st.level == "out" then ns.Print("|cffff6666Out of " .. label .. ".|r")
            else ns.Print((st.level == "critical" and "|cffff6666Almost out of " or "|cffffc14dLow on ") .. label .. ":|r " .. ns.Ammo.Summary(st)) end
        end
        lastAmmoLevel = st.level
    end
    local pt = ns.Pet.State()
    if ns.db.char.pet.warn and pt.has and pt.happiness then
        if lastHappiness and pt.happiness < lastHappiness then
            ns.Print(("%s is now %s.%s"):format(pt.name or "Your pet", (pt.happinessText or "?"):lower(),
                pt.best and (" Feed it " .. (pt.best.name or "food") .. ".") or " You have no food it eats."))
        end
        lastHappiness = pt.happiness
    elseif not pt.has then
        lastHappiness = nil
    end
end
ns.Announce = Announce

-- Coalesce bursts of bag/inventory events into one refresh.
local pending
local function Refresh()
    if pending then return end
    pending = true
    C_Timer.After(0.4, function()
        pending = false
        pcall(Announce)
        pcall(ns.Panel.Refresh)
        if not InCombatLockdown() then pcall(ns.FeedButton.Refresh) end
        if ns.Merchant.open then pcall(ns.MerchantCard.Refresh) end
        ns.UI.Refresh()
        ns.UI.UpdateMinimap()
    end)
end
ns.Refresh = Refresh

local function OnLogin()
    if ns.disabled then
        ns.Print(("This addon is for WoW Forever only (needs WOW_PROJECT_ID %d, this client reports %s). It will stay off."):format(
            ns.FOREVER_PROJECT_ID, tostring(WOW_PROJECT_ID)))
        return
    end
    GunnarsAddonDB, GunnarsAddonCharDB = ns.DB.Init(GunnarsAddonDB, GunnarsAddonCharDB)
    local _, class = UnitClass("player")
    ns.isHunter = (class == "HUNTER")

    ns.UI.MinimapButton()
    ns.UI.RegisterSettings()
    ns.Protect.Install()

    for _, ev in ipairs({ "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "BAG_UPDATE_DELAYED", "PLAYER_EQUIPMENT_CHANGED",
        "UNIT_INVENTORY_CHANGED", "UNIT_PET", "UNIT_HAPPINESS", "PET_STABLE_UPDATE", "GET_ITEM_INFO_RECEIVED",
        "MERCHANT_SHOW", "MERCHANT_UPDATE", "MERCHANT_CLOSED", "PLAYER_ENTERING_WORLD" }) do
        pcall(f.RegisterEvent, f, ev)
    end

    if not ns.isHunter then
        ns.Print("You're not a Hunter, so the panel and warnings stay off. /gunnar opens the window.")
    end
    C_Timer.After(3, function()
        pcall(Announce)
        pcall(ns.Panel.Refresh)
        pcall(ns.FeedButton.Refresh)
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
    if event == "PLAYER_REGEN_DISABLED" then
        ns.Ammo.FightStart()
    elseif event == "PLAYER_REGEN_ENABLED" then
        local rec = ns.Ammo.FightEnd()
        if rec then ns.Debug(("fight: %d shots in %d s"):format(rec.shots, rec.secs)) end
        Refresh()
    elseif event == "UNIT_INVENTORY_CHANGED" or event == "UNIT_PET" then
        local unit = ...
        if unit == "player" then Refresh() end
    elseif event == "UNIT_HAPPINESS" then
        local unit = ...
        if unit == "pet" or unit == nil then Refresh() end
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
        if ns.db.char.protect.ignoreQuiverInCleanUp then pcall(ns.Protect.ApplyCleanUpFlag, true) end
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
ns.On("MINIMAP_TOGGLE", function() ns.UI.MinimapButton() end)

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
        options = "settings", config = "settings", about = "about", warnings = "warnings", merchant = "merchant", quiver = "ammo" }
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
        ns.db.char.panel.enabled = not ns.db.char.panel.enabled
        ns.Panel.Refresh()
        ns.Print("Needs attention panel " .. (ns.db.char.panel.enabled and "shown." or "hidden."))
    elseif cmd == "feed" then
        if InCombatLockdown() then ns.Print("Out of combat only.") return end
        ns.FeedButton.ResetPosition()
        ns.Print("Feed Pet button moved back to its default spot.")
    elseif cmd == "reset-usage" then
        ns.Ammo.ResetUsage()
        ns.Print("Ammo usage history cleared.")
    elseif cmd == "debug" then
        Debug()
    elseif screens[cmd] then
        ns.UI.Open(screens[cmd])
    else
        ns.Print("/gunnar [home|ammo|pet|protection|settings|about] · /gunnar protect|unprotect <item> · /gunnar panel · /gunnar feed (reset button) · /gunnar reset-usage · /gunnar debug")
    end
end

SLASH_GUNNARSADDON1 = "/gunnar"
SLASH_GUNNARSADDON2 = "/hunter"
SlashCmdList.GUNNARSADDON = Slash
