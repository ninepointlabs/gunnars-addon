-- Feed Pet button: one press (out of combat) casts Feed Pet on the food the Pet
-- screen marks "Feed next".
--
-- Blizzard rules this follows (same as the sister addons' secure buttons):
--   * A secure action button does the cast; every feed needs your click. The
--     addon never feeds by itself.
--   * What it feeds only changes out of combat (Feed Pet can't be used in
--     combat anyway). It casts through its own "/cast Feed Pet" + "/use bag slot"
--     lines (type=macro; type=spell failed on Forever for the sister addons).
--   * Shown and hidden only out of combat. Shift-drag to move.
local _, ns = ...
local UI = ns.UI

local Feed = {}
ns.FeedButton = Feed

Feed.NAME = "GunnarsFeedPetButton"
local btn

function Feed.ShouldShow(pt)
    pt = pt or ns.Pet.State()
    return ns.Features.On("feedButton") and pt.has and not pt.dead and pt.best ~= nil and true or false
end

local function place()
    btn:ClearAllPoints()
    local p = ns.db.char.feedBar.point
    if p then btn:SetPoint(p[1], UIParent, p[2] or p[1], p[3], p[4]) else btn:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -220, -170) end
end

function Feed.Build()
    if btn then return btn end
    btn = CreateFrame("Button", Feed.NAME, UIParent, "SecureActionButtonTemplate, BackdropTemplate")
    btn:SetSize(40, 40)
    btn:SetFrameStrata("MEDIUM")
    btn:SetClampedToScreen(true)
    btn:SetMovable(true)
    UI.Backdrop(btn, { 0, 0, 0, 0.6 }, UI.C.border)
    btn.icon = btn:CreateTexture(nil, "ARTWORK")
    btn.icon:SetPoint("TOPLEFT", 2, -2)
    btn.icon:SetPoint("BOTTOMRIGHT", -2, 2)
    btn.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    btn.icon:SetTexture(ns.Pet.ICON)
    btn.food = btn:CreateTexture(nil, "OVERLAY")
    btn.food:SetSize(18, 18)
    btn.food:SetPoint("BOTTOMRIGHT", 2, -2)
    btn.count = UI.Text(btn, 10)
    UI.Font(btn.count, 10, "OUTLINE")
    btn.count:SetPoint("TOPRIGHT", -2, -2)
    btn.count:SetJustifyH("RIGHT")
    btn:RegisterForClicks("AnyUp", "AnyDown")
    btn:SetAttribute("useOnKeyDown", false)
    btn:RegisterForDrag("LeftButton")
    btn:SetScript("OnDragStart", function(s) if IsShiftKeyDown() and not InCombatLockdown() then s:StartMoving() end end)
    btn:SetScript("OnDragStop", function(s)
        s:StopMovingOrSizing()
        local point, _, rel, x, y = s:GetPoint()
        ns.db.char.feedBar.point = { point, rel, x, y }
    end)
    btn:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetText("Feed Pet", 1, 0.82, 0)
        if s.foodName then GameTooltip:AddLine("Feeds: " .. s.foodName .. (s.foodWhy and (" (" .. s.foodWhy .. ")") or ""), 1, 1, 1, true) end
        if s.mood then GameTooltip:AddLine("Your pet is " .. s.mood:lower() .. ".", 0.85, 0.85, 0.85, true) end
        GameTooltip:AddLine("One click = one feed, out of combat. Shift-drag to move.", 0.6, 0.6, 0.6, true)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    btn:HookScript("PostClick", function(_, _, down)
        if down then return end
        C_Timer.After(1, function() pcall(Feed.Refresh) end)
    end)
    place()
    btn:Hide()
    return btn
end

-- Re-aim and show/hide. Out of combat only.
function Feed.Refresh()
    if not ns.db or InCombatLockdown() then return end
    if not ns.Features.On("feedButton") and not btn then return end -- off: never built
    Feed.Build()
    local pt = ns.Pet.State()
    if not Feed.ShouldShow(pt) then
        btn:SetAttribute("type", nil)
        btn:SetAttribute("macrotext", nil)
        btn:Hide()
        return
    end
    local food = pt.best
    btn:SetAttribute("type", "macro")
    btn:SetAttribute("macrotext", ns.Pet.FeedMacro(food))
    btn.food:SetTexture(food.icon)
    btn.count:SetText(pt.foodCount)
    btn.foodName, btn.foodWhy, btn.mood = food.name, ns.Pet.TIER_TEXT[food.tier], pt.happinessText
    local warn = pt.happiness and pt.happiness < 3
    btn:SetBackdropBorderColor(unpack(warn and UI.C.warn or UI.C.border))
    btn:Show()
end

function Feed.ResetPosition()
    if not btn or InCombatLockdown() then return end
    ns.db.char.feedBar.point = nil
    place()
end
