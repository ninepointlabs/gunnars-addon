-- The small on-screen "Needs attention" panel. Plain frame: it only shows text
-- and opens the window on click. Drag to move (unless locked).
local _, ns = ...
local UI = ns.UI

local Panel = {}
ns.Panel = Panel

Panel.MAX_LINES = 5
local f

local COLORS = { bad = UI.C.bad, warn = UI.C.warn, info = UI.C.info }

local function build()
    if f then return f end
    f = CreateFrame("Button", "GunnarsAddonPanel", UIParent, "BackdropTemplate")
    f:SetSize(250, 40)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    UI.Backdrop(f, { 0.05, 0.05, 0.07, 0.82 }, UI.C.border)
    f:SetScript("OnDragStart", function(self) if not ns.db.char.panel.locked then self:StartMoving() end end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, rel, x, y = self:GetPoint()
        ns.db.char.panel.point = { point, rel, x, y }
    end)
    f:SetScript("OnClick", function() UI.Open("home") end)
    f:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(ns.TITLE)
        for _, e in ipairs(self.entries or {}) do
            local c = COLORS[e.kind] or UI.C.text
            GameTooltip:AddLine(e.title, c[1], c[2], c[3], true)
            if e.detail then GameTooltip:AddLine(e.detail, 0.8, 0.8, 0.8, true) end
        end
        GameTooltip:AddLine("Click: open · Drag: move", 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.title = UI.Text(f, 10, UI.C.dim)
    f.title:SetPoint("TOPLEFT", 8, -6)
    f.title:SetText("NEEDS ATTENTION")
    f.lines = {}
    for i = 1, Panel.MAX_LINES do
        local icon = f:CreateTexture(nil, "ARTWORK")
        icon:SetSize(14, 14)
        icon:SetPoint("TOPLEFT", 8, -20 - (i - 1) * 18)
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local text = UI.Text(f, 11)
        text:SetPoint("LEFT", icon, "RIGHT", 6, 0)
        text:SetWidth(222)
        text:SetWordWrap(false)
        f.lines[i] = { icon = icon, text = text }
    end
    Panel.Place()
    return f
end

function Panel.Place()
    if not f then return end
    f:ClearAllPoints()
    local p = ns.db.char.panel.point
    if p then f:SetPoint(p[1], UIParent, p[2] or p[1], p[3], p[4]) else f:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -220, -220) end
end

-- What the panel shows (tests read it): list of entries, and whether it's visible.
function Panel.View()
    local cfg = ns.db.char.panel
    local list = ns.Attention.List()
    local show = ns.Features.On("panel") and ns.isHunter and (#list > 0 or not cfg.onlyWhenNeeded) or false
    return list, show
end

function Panel.Refresh()
    if not ns.db then return end
    if not ns.Features.On("panel") then
        if f then f:Hide() end
        return
    end
    build()
    local list, show = Panel.View()
    f.entries = list
    if not show then f:Hide() return end
    local n = math.min(#list, Panel.MAX_LINES)
    for i = 1, Panel.MAX_LINES do
        local line, e = f.lines[i], list[i]
        if e and i <= n then
            line.icon:SetTexture(e.icon)
            line.icon:Show()
            line.text:SetTextColor(unpack(COLORS[e.kind] or UI.C.text))
            line.text:SetText(e.title)
            line.text:Show()
        else
            line.icon:Hide()
            line.text:Hide()
        end
    end
    if #list == 0 then
        f.lines[1].text:SetTextColor(unpack(UI.C.good))
        f.lines[1].text:SetText("All set")
        f.lines[1].text:Show()
        n = 1
    elseif #list > Panel.MAX_LINES then
        f.lines[Panel.MAX_LINES].text:SetText("+" .. (#list - Panel.MAX_LINES + 1) .. " more (click)")
    end
    f:SetHeight(24 + n * 18)
    f:Show()
end
