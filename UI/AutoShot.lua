-- Auto Shot bar (feature "autoShot") and dead zone warning (feature "deadZone").
--
-- How it knows when you shoot, without the combat log (research/ADDON-SURVEY.md 3.2):
--   * PLAYER_SWING (swingDuration, swingType): Forever's own swing event fires once
--     per Auto Shot with swingType 2 (ranged) and the shot interval, a plain number.
--   * UNIT_SPELLCAST_SUCCEEDED for "player", spell 75 (Auto Shot): a second anchor,
--     used when PLAYER_SWING carries no readable duration.
--   * START_AUTOREPEAT_SPELL / STOP_AUTOREPEAT_SPELL: Auto Shot on and off.
--   * UNIT_SPELLCAST_FAILED_QUIET for spell 75: you moved and the shot waits.
-- When the interval is hidden, the bar uses your weapon's speed learned out of
-- combat (UnitRangedDamage is readable then). If nothing is known, the bar only
-- says "Auto Shot on" and never guesses a time.
--
-- The last half second before a shot is when moving cancels it (the game
-- retries about every 0.5 s), so that part of the bar is marked "stand still".
--
-- Dead zone: your target is too close for Auto Shot and too far for melee.
-- C_Spell.IsSpellInRange for Auto Shot and a melee spell you know, plus
-- CheckInteractDistance(target, 3) (about 10 yards) to tell "too close" from
-- "too far". Any unreadable answer shows nothing rather than a guess.
local _, ns = ...
local UI = ns.UI

local AS = {}
ns.AutoShot = AS

AS.SPELL = 75           -- Auto Shot
AS.STILL = 0.5          -- seconds before a shot when moving cancels it
AS.SWING_RANGED = 2     -- Enum.PlayerSwingType.Ranged
AS.MELEE = { "Raptor Strike", "Wing Clip", "Mongoose Bite" }

local f
AS.state = { on = false, last = nil, dur = nil, delayed = false }

local function cfg() return ns.db.char.autoShot end
local function readable(v) return ns.Readable(v) end

local function weaponID()
    return readable(GetInventoryItemID("player", ns.Items.INVSLOT_RANGED))
end

-- Out of combat: remember the weapon's shot interval (it's secret in combat).
function AS.LearnSpeed()
    if InCombatLockdown() or not UnitRangedDamage then return nil end
    local ok, speed = pcall(UnitRangedDamage, "player")
    speed = ok and readable(speed) or nil
    local wid = weaponID()
    if speed and speed > 0 and wid then
        cfg().speeds[wid] = math.floor(speed * 1000 + 0.5) / 1000
        return speed
    end
    return nil
end

function AS.KnownSpeed()
    local wid = weaponID()
    return wid and cfg().speeds[wid] or nil
end

-- A shot just went off (from PLAYER_SWING or the spell event).
function AS.Shot(duration)
    local s = AS.state
    s.on = true
    s.last = GetTime()
    s.dur = readable(duration) or AS.KnownSpeed()
    s.delayed = false
    AS.Refresh()
end

-- Pure view model (tests read it): { show, fill (0-1 or nil), still, text, band }.
function AS.View(now)
    now = now or GetTime()
    local s = AS.state
    local v = { show = false }
    if not ns.isHunter or not AS.AnyOn() then return v end
    v.band = ns.Features.On("deadZone") and AS.Band() or nil
    local bar = ns.Features.On("autoShot") and s.on
    v.bar = bar and true or false
    if not bar and not v.band then return v end
    v.show = true
    if not bar then return v end
    if s.last and s.dur and s.dur > 0 then
        local t = now - s.last
        v.fill = math.min(1, math.max(0, t / s.dur))
        local left = s.dur - t
        v.still = left <= AS.STILL
        v.text = s.delayed and "Moving: shot waits" or (v.still and "Stand still" or ("%.1f"):format(math.max(0, left)))
    else
        v.text = s.delayed and "Moving: shot waits" or "Auto Shot on"
    end
    return v
end

function AS.AnyOn()
    return ns.Features.On("autoShot") or ns.Features.On("deadZone")
end

-- Does anything need the OnUpdate right now? (Auto Shot running, or a hostile target to range-check.)
function AS.Active()
    if not ns.isHunter then return false end
    if ns.Features.On("autoShot") and AS.state.on then return true end
    return ns.Features.On("deadZone") and UnitExists("target") and UnitCanAttack ~= nil and UnitCanAttack("player", "target") and true or false
end

local function inRange(spell, unit)
    if not (C_Spell and C_Spell.IsSpellInRange) then return nil end
    local ok, r = pcall(C_Spell.IsSpellInRange, spell, unit)
    if not ok then return nil end
    r = readable(r)
    if r == nil then return nil end
    return r == true or r == 1
end

local function knownMelee()
    for _, n in ipairs(AS.MELEE) do
        if ns.Spells.Known(n) then return n end
    end
    return nil
end

-- "dead" (too close to shoot, too far to hit), "melee", "ranged", "far" or nil (no hostile target / unknown).
function AS.Band()
    if not UnitExists("target") or not (UnitCanAttack and UnitCanAttack("player", "target")) then return nil end
    if UnitIsDead and UnitIsDead("target") then return nil end
    local ranged = inRange("Auto Shot", "target")
    if ranged == true then return "ranged" end
    local melee = knownMelee()
    local m = melee and inRange(melee, "target")
    if m == true then return "melee" end
    if ranged == nil then return nil end
    local near
    if CheckInteractDistance then
        local ok, r = pcall(CheckInteractDistance, "target", 3)
        if ok then near = readable(r) end
    end
    if near == true and m == false then return "dead" end
    if near == false then return "far" end
    return nil
end

AS.BAND_TEXT = {
    dead = { "Dead zone: step back", UI.C.bad },
    melee = { "Melee range", UI.C.warn },
    ranged = { "In range", UI.C.good },
    far = { "Too far", UI.C.dim },
}

local function build()
    if f then return f end
    f = CreateFrame("Frame", "GunnarsAddonAutoShot", UIParent, "BackdropTemplate")
    f:SetSize(180, 14)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    UI.Backdrop(f, { 0, 0, 0, 0.6 }, UI.C.border)
    f:SetScript("OnDragStart", function(s) if not cfg().locked and not InCombatLockdown() then s:StartMoving() end end)
    f:SetScript("OnDragStop", function(s)
        s:StopMovingOrSizing()
        local point, _, rel, x, y = s:GetPoint()
        cfg().point = { point, rel, x, y }
    end)
    f.fill = f:CreateTexture(nil, "ARTWORK")
    f.fill:SetTexture(UI.WHITE)
    f.fill:SetPoint("TOPLEFT", 1, -1)
    f.fill:SetPoint("BOTTOMLEFT", 1, 1)
    f.still = f:CreateTexture(nil, "BORDER")
    f.still:SetTexture(UI.WHITE)
    f.still:SetPoint("TOPRIGHT", -1, -1)
    f.still:SetPoint("BOTTOMRIGHT", -1, 1)
    f.text = UI.Text(f, 10)
    UI.Font(f.text, 10, "OUTLINE")
    f.text:SetPoint("CENTER")
    f.text:SetJustifyH("CENTER")
    f.text:SetWordWrap(false)
    f.band = UI.Text(f, 11)
    UI.Font(f.band, 11, "OUTLINE")
    f.band:SetPoint("BOTTOM", f, "TOP", 0, 3)
    f.band:SetJustifyH("CENTER")
    f.band:SetWordWrap(false)
    AS.Place()
    f:Hide()
    return f
end

function AS.Place()
    if not f then return end
    f:ClearAllPoints()
    local p = cfg().point
    if p then f:SetPoint(p[1], UIParent, p[2] or p[1], p[3], p[4]) else f:SetPoint("CENTER", UIParent, "CENTER", 0, -170) end
end

function AS.Frame() return f end

local elapsed = 0
local function onUpdate(_, dt)
    elapsed = elapsed + dt
    if elapsed < 0.05 then return end
    elapsed = 0
    AS.Draw()
end

function AS.Draw()
    if not f then return end
    local v = AS.View()
    if not v.show then
        f:Hide()
        if not AS.Active() then f:SetScript("OnUpdate", nil) end
        return
    end
    local w = f:GetWidth() - 2
    local a = UI.Accent()
    f:EnableMouse(v.bar and not cfg().locked and true or false) -- the dead zone line alone never catches clicks
    f:SetBackdropColor(0, 0, 0, v.bar and 0.6 or 0)
    f:SetBackdropBorderColor(unpack(v.bar and UI.C.border or { 0, 0, 0, 0 }))
    if v.fill then
        f.fill:SetColorTexture(a[1], a[2], a[3], v.still and 1 or 0.6)
        f.fill:SetWidth(math.max(1, w * v.fill))
        f.fill:Show()
        local s = AS.state
        f.still:SetColorTexture(1, 0.76, 0.3, 0.35)
        f.still:SetWidth(math.max(1, w * math.min(1, AS.STILL / s.dur)))
        f.still:Show()
    else
        f.fill:Hide()
        f.still:Hide()
    end
    f.text:SetText(v.text or "")
    local b = v.band and AS.BAND_TEXT[v.band]
    if b then
        f.band:SetTextColor(unpack(b[2]))
        f.band:SetText(b[1])
    else
        f.band:SetText("")
    end
    f:Show()
end

-- Show/hide and start/stop the OnUpdate. Off means no frame and no OnUpdate.
function AS.Refresh()
    if not ns.db then return end
    if not ns.Features.On("autoShot") then AS.state.on, AS.state.last = false, nil end
    if not AS.AnyOn() then
        if f then
            f:SetScript("OnUpdate", nil)
            f:Hide()
        end
        return
    end
    build()
    if AS.Active() then
        f:SetScript("OnUpdate", onUpdate)
        AS.Draw()
    else
        f:SetScript("OnUpdate", nil)
        f:Hide()
    end
end

-- Event handlers (Core/Boot.lua routes these only while the feature is on).
function AS.OnSwing(duration, swingType)
    swingType = readable(swingType)
    if swingType ~= AS.SWING_RANGED then return end
    AS.state.swingEvent = true
    AS.Shot(duration)
end

function AS.OnSpellcast(event, unit, _, spellID)
    if unit ~= "player" then return end
    spellID = readable(spellID)
    if spellID ~= AS.SPELL then return end
    if event == "UNIT_SPELLCAST_FAILED_QUIET" then
        AS.state.delayed = true
        AS.Refresh()
    elseif not AS.state.swingEvent then
        AS.Shot(nil) -- PLAYER_SWING is the better anchor when the client sends it
    end
end

function AS.OnAutoRepeat(on)
    local s = AS.state
    s.on = on and true or false
    if not on then s.last, s.delayed = nil, false end
    if on and not s.dur then s.dur = AS.KnownSpeed() end
    AS.Refresh()
end
