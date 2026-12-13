-- Main window: header, grouped sidebar, scrolling content. Same look as the
-- sister addons. A screen whose feature is off is hidden from the sidebar
-- (panel.enabled), and an empty sidebar group hides its title.
local _, ns = ...
local UI = ns.UI

ns.Panels = {}
ns.PanelOrder = {}

-- Panels register themselves: { key, label, render(layout, ctx), badge(), setSub(sub), enabled() }
function UI.RegisterPanel(p)
    ns.Panels[p.key] = p
    table.insert(ns.PanelOrder, p.key)
end

function UI.PanelEnabled(key)
    local p = ns.Panels[key]
    if not p then return false end
    if not p.enabled then return true end
    local ok, on = pcall(p.enabled)
    return ok and on and true or false
end

UI.NAV = {
    { title = nil, keys = { "home" } },
    { title = "Supplies", keys = { "ammo", "pet" } },
    { title = "Hunter", keys = { "learn" } },
    { title = "Bags", keys = { "protection" } },
    { title = "More", keys = { "settings" } },
}

-- Slash words and links -> screen + sub-tab.
UI.ALIASES = {
    overview = { "home" }, attention = { "home" }, quiver = { "ammo" }, food = { "pet" }, feed = { "pet" },
    protect = { "protection" }, lock = { "protection" }, options = { "settings" }, config = { "settings" },
    about = { "settings", "About" }, warnings = { "settings", "Warnings" }, merchant = { "settings", "Merchant" },
    features = { "settings", "Features" }, news = { "settings", "What's new" }, bars = { "settings", "Bars" },
    guide = { "learn" }, guides = { "learn" }, specs = { "learn" },
}

local W, H, SIDE, HEAD = 900, 620, 200, 56
local CONTENT_W = W - SIDE - 2 - 28 - 34 - 6
local frame

local function ctx()
    local _, class = UnitClass("player")
    return {
        level = UnitLevel("player") or 1,
        race = UnitRace("player"),
        faction = UnitFactionGroup("player"),
        name = UnitName("player"),
        class = class,
    }
end
UI.Ctx = ctx

local function UpdateNav()
    local a = UI.Accent()
    for key, b in pairs(frame.navButtons) do
        local p = ns.Panels[key]
        local selected = frame.current == key
        b.bg:SetColorTexture(1, 1, 1, selected and 0.07 or 0)
        b.bar:SetColorTexture(a[1], a[2], a[3], selected and 1 or 0)
        b.text:SetTextColor(unpack(selected and { 1, 1, 1 } or { 0.84, 0.84, 0.886 }))
        local n = p and p.badge and p.badge() or 0
        if n and n > 0 then
            b.badge.text:SetText(n > 99 and "99+" or tostring(n))
            b.badge:SetWidth(math.max(20, b.badge.text:GetStringWidth() + 12))
            b.badge:Show()
        else
            b.badge:Hide()
        end
    end
end

function UI.Refresh()
    if not frame or not frame:IsShown() then return end
    UpdateNav()
    local key = frame.current
    local p = ns.Panels[key]
    local view = key and frame.views[key]
    if not view then return end
    view.layout:Reset(CONTENT_W)
    local ok, err = pcall(p.render, view.layout, ctx())
    if not ok then
        view.layout:Text(UI.Hex(UI.C.bad) .. "This panel hit an error: " .. tostring(err) .. "|r")
        ns.Debug(err)
    end
    view.layout:Finish()
    UI.currentNotes = view.layout.notes
end

function UI.Select(key, sub)
    local alias = UI.ALIASES[key or ""]
    if alias then key, sub = alias[1], sub or alias[2] end
    if not ns.Panels[key] or not UI.PanelEnabled(key) then key, sub = "home", nil end
    UI.Build()
    if sub and ns.Panels[key].setSub then ns.Panels[key].setSub(sub) end
    if frame.current and frame.views[frame.current] then frame.views[frame.current].content:Hide() end
    frame.current = key
    ns.db.char.window.tab = key
    local view = frame.views[key]
    if not view then
        local content = CreateFrame("Frame", nil, frame.scroll)
        content:SetSize(CONTENT_W + 20, 1)
        view = { content = content, layout = UI.NewLayout(content, CONTENT_W) }
        frame.views[key] = view
    end
    frame.scroll:SetScrollChild(view.content)
    view.content:Show()
    frame.scroll:SetVerticalScroll(0)
    UI.Refresh()
end

function UI.Build()
    if frame then return frame end
    frame = CreateFrame("Frame", "GunnarsAddonFrame", UIParent, "BackdropTemplate")
    frame:SetSize(W, H)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("HIGH")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    UI.Backdrop(frame, UI.C.bg, UI.C.border)
    table.insert(UISpecialFrames, "GunnarsAddonFrame")
    frame.views, frame.navButtons = {}, {}

    -- Header
    local head = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    head:SetPoint("TOPLEFT", 1, -1)
    head:SetPoint("TOPRIGHT", -1, -1)
    head:SetHeight(HEAD)
    UI.Backdrop(head, UI.C.head, { 0, 0, 0, 0 })
    local rule = head:CreateTexture(nil, "ARTWORK")
    rule:SetPoint("BOTTOMLEFT")
    rule:SetPoint("BOTTOMRIGHT")
    rule:SetHeight(1)
    rule:SetColorTexture(unpack(UI.C.softBorder))
    local logo = head:CreateTexture(nil, "ARTWORK")
    logo:SetSize(24, 24)
    logo:SetPoint("LEFT", 18, 0)
    logo:SetTexture(ns.ICON)
    logo:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    local title = UI.Text(head, 16)
    title:SetPoint("LEFT", logo, "RIGHT", 12, 0)
    title:SetText(ns.TITLE)
    local tag = UI.Text(head, 11, UI.C.dim)
    tag:SetPoint("LEFT", title, "RIGHT", 10, -1)
    tag:SetText("WoW Forever · " .. (tostring(ns.VERSION):match("^v") and ns.VERSION or ("v" .. ns.VERSION)))
    local close = CreateFrame("Button", nil, head, "UIPanelCloseButton")
    close:SetPoint("RIGHT", -8, 0)

    -- Sidebar
    local side = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    side:SetPoint("TOPLEFT", 1, -(HEAD + 1))
    side:SetPoint("BOTTOMLEFT", 1, 1)
    side:SetWidth(SIDE)
    UI.Backdrop(side, UI.C.side, { 0, 0, 0, 0 })
    local sideRule = side:CreateTexture(nil, "ARTWORK")
    sideRule:SetPoint("TOPRIGHT")
    sideRule:SetPoint("BOTTOMRIGHT")
    sideRule:SetWidth(1)
    sideRule:SetColorTexture(unpack(UI.C.softBorder))

    frame.side, frame.groupLabels = side, {}
    for gi, group in ipairs(UI.NAV) do
        if group.title then
            local lbl = UI.Text(side, 11, UI.C.label)
            lbl:SetText(group.title:upper())
            frame.groupLabels[gi] = lbl
        end
        for _, key in ipairs(group.keys) do
            local p = ns.Panels[key]
            if p then
                local t = CreateFrame("Button", nil, side)
                t:SetSize(SIDE - 24, 34)
                t.bg = t:CreateTexture(nil, "BACKGROUND")
                t.bg:SetAllPoints()
                t.bar = t:CreateTexture(nil, "ARTWORK")
                t.bar:SetPoint("TOPLEFT")
                t.bar:SetPoint("BOTTOMLEFT")
                t.bar:SetWidth(3)
                t.text = UI.Text(t, 14)
                t.text:SetPoint("LEFT", 14, 0)
                t.text:SetWordWrap(false)
                t.text:SetText(p.label)
                t.badge = CreateFrame("Frame", nil, t, "BackdropTemplate")
                t.badge:SetSize(22, 18)
                t.badge:SetPoint("RIGHT", -8, 0)
                UI.Backdrop(t.badge, UI.C.badge, { 0, 0, 0, 0 })
                t.badge.text = UI.Text(t.badge, 11)
                t.badge.text:SetPoint("CENTER")
                t.badge.text:SetJustifyH("CENTER")
                t.badge:Hide()
                t:SetScript("OnEnter", function(s) if frame.current ~= key then s.bg:SetColorTexture(1, 1, 1, 0.04) end end)
                t:SetScript("OnLeave", function(s) if frame.current ~= key then s.bg:SetColorTexture(1, 1, 1, 0) end end)
                t:SetScript("OnClick", function() UI.Select(key) end)
                frame.navButtons[key] = t
            end
        end
    end
    local foot = UI.Text(side, 10, UI.C.dim)
    foot:SetPoint("BOTTOMLEFT", 24, 14)
    foot:SetWidth(SIDE - 36)
    foot:SetText("Advice and one-press helpers. Nothing casts, buys, sells or feeds without your click.")

    -- Body / scroll
    frame.body = CreateFrame("Frame", nil, frame)
    frame.body:SetPoint("TOPLEFT", side, "TOPRIGHT", 0, 0)
    frame.body:SetPoint("BOTTOMRIGHT", -1, 1)
    frame.scroll = CreateFrame("ScrollFrame", nil, frame.body, "UIPanelScrollFrameTemplate")
    frame.scroll:SetPoint("TOPLEFT", 28, -22)
    frame.scroll:SetPoint("BOTTOMRIGHT", -34, 14)

    frame:SetScript("OnShow", function() UI.Refresh() end)
    frame:Hide()
    UI.RefreshNav()
    return frame
end

-- Lay out the sidebar: screens whose feature is off are hidden.
function UI.RefreshNav()
    if not frame or not frame.side then return end
    local y = -12
    for gi, group in ipairs(UI.NAV) do
        local any = false
        for _, key in ipairs(group.keys) do if frame.navButtons[key] and UI.PanelEnabled(key) then any = true end end
        local lbl = frame.groupLabels[gi]
        if any then y = y - 6 end
        if lbl then
            lbl:ClearAllPoints()
            if any then
                lbl:SetPoint("TOPLEFT", 24, y)
                lbl:Show()
                y = y - 20
            else
                lbl:Hide()
            end
        end
        for _, key in ipairs(group.keys) do
            local t = frame.navButtons[key]
            if t then
                t:ClearAllPoints()
                if UI.PanelEnabled(key) then
                    t:SetPoint("TOPLEFT", 12, y)
                    t:Show()
                    y = y - 36
                else
                    t:Hide()
                end
            end
        end
    end
    local cur = frame.current
    if type(cur) == "string" and not UI.PanelEnabled(cur) and frame:IsShown() then UI.Select("home") end
end

function UI.IsShown()
    return frame and frame:IsShown() or false
end

function UI.Toggle(key)
    UI.Build()
    if frame:IsShown() and (not key or key == frame.current) then
        frame:Hide()
        return
    end
    frame:Show()
    UI.Select(key or frame.current or ns.db.char.window.tab or "home")
end

function UI.Open(key, sub)
    UI.Build()
    frame:Show()
    UI.Select(key or frame.current or ns.db.char.window.tab or "home", sub)
end
