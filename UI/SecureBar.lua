-- A small row of secure buttons, shared by the Hunter bar and the consumables bar.
--
-- Blizzard rules (same as the sister addons' bars):
--   * Every action is a secure button press: one press = one action.
--   * type=macro with the addon's own macrotext ("/cast X", "/use bag slot").
--     type=spell failed to cast on Forever for the sister addons.
--   * Attributes, showing and hiding change only out of combat. In combat the
--     bar keeps what it had; only counts and icons are redrawn.
--   * Drag to move while unlocked and out of combat.
local _, ns = ...
local UI = ns.UI

local Bar = {}
Bar.__index = Bar
UI.SecureBar = Bar

Bar.SIZE, Bar.GAP = 34, 4

-- opts: name, cfg (function -> saved table with point/locked/scale/vertical), defaultPoint {point, x, y}
function Bar.New(opts)
    return setmetatable({ opts = opts, cells = {}, order = {}, shown = {} }, Bar)
end

function Bar:Cfg() return self.opts.cfg() end

function Bar:Holder()
    if self.holder then return self.holder end
    local h = CreateFrame("Frame", self.opts.name, UIParent, "BackdropTemplate")
    h:SetSize(Bar.SIZE, Bar.SIZE)
    h:SetFrameStrata("MEDIUM")
    h:SetClampedToScreen(true)
    h:SetMovable(true)
    h:EnableMouse(true)
    h:RegisterForDrag("LeftButton")
    h:SetScript("OnDragStart", function(s) if not self:Cfg().locked and not InCombatLockdown() then s:StartMoving() end end)
    h:SetScript("OnDragStop", function(s)
        s:StopMovingOrSizing()
        local point, _, rel, x, y = s:GetPoint()
        self:Cfg().point = { point, rel, x, y }
    end)
    self.holder = h
    self:Place()
    h:Hide()
    return h
end

function Bar:Place()
    if not self.holder or InCombatLockdown() then return end
    local h, p = self.holder, self:Cfg().point
    h:ClearAllPoints()
    local d = self.opts.defaultPoint
    if p then h:SetPoint(p[1], UIParent, p[2] or p[1], p[3], p[4]) else h:SetPoint(d[1], UIParent, d[1], d[2], d[3]) end
    h:SetScale(self:Cfg().scale or 1)
end

function Bar:ResetPosition()
    if InCombatLockdown() then return false end
    self:Cfg().point = nil
    self:Place()
    return true
end

-- One secure cell. Built once; never destroyed (secure frames can't be).
function Bar:Cell(key)
    if self.cells[key] then return self.cells[key] end
    local h = self:Holder()
    local b = CreateFrame("Button", self.opts.name .. "_" .. key, h, "SecureActionButtonTemplate, BackdropTemplate")
    b:SetSize(Bar.SIZE, Bar.SIZE)
    UI.Backdrop(b, { 0, 0, 0, 0.6 }, UI.C.border)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", 2, -2)
    b.icon:SetPoint("BOTTOMRIGHT", -2, 2)
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.count = UI.Text(b, 10)
    UI.Font(b.count, 10, "OUTLINE")
    b.count:SetPoint("BOTTOMRIGHT", -2, 2)
    b.count:SetJustifyH("RIGHT")
    b.count:SetWordWrap(false)
    b:RegisterForClicks("AnyUp", "AnyDown")
    b:SetAttribute("useOnKeyDown", false)
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnDragStart", function() if not self:Cfg().locked and not InCombatLockdown() then h:StartMoving() end end)
    b:SetScript("OnDragStop", function() h:GetScript("OnDragStop")(h) end)
    b:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:SetText(s.tipTitle or "", 1, 0.82, 0)
        for _, line in ipairs(s.tipLines or {}) do GameTooltip:AddLine(line, 1, 1, 1, true) end
        GameTooltip:AddLine(self:Cfg().locked and "One press = one action." or "One press = one action. Drag to move.", 0.6, 0.6, 0.6, true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:HookScript("PostClick", function(_, _, down)
        if down then return end
        if self.opts.afterClick then C_Timer.After(0.8, self.opts.afterClick) end
    end)
    b:Hide()
    self.cells[key] = b
    table.insert(self.order, key)
    return b
end

-- Arm one mouse button of a cell. suffix "" = any button, "1" left, "2" right, "3" middle.
function Bar.Arm(b, suffix, macrotext)
    b:SetAttribute("type" .. suffix, macrotext and "macro" or nil)
    b:SetAttribute("macrotext" .. suffix, macrotext)
end

-- Apply a layout: specs = { {key, icon, count, tipTitle, tipLines, macros = { [""|"1"|"2"|"3"] = text }, tint} }.
-- Out of combat only (returns false in combat). Cells not listed are disarmed and hidden.
function Bar:Apply(specs)
    if InCombatLockdown() then return false end
    local h = self:Holder()
    local want = {}
    for _, s in ipairs(specs) do want[s.key] = s end
    for _, key in ipairs(self.order) do
        if not want[key] then
            local b = self.cells[key]
            for _, sfx in ipairs({ "", "1", "2", "3" }) do Bar.Arm(b, sfx, nil) end
            b:Hide()
        end
    end
    self.shown = {}
    local vertical = self:Cfg().vertical
    for i, s in ipairs(specs) do
        local b = self:Cell(s.key)
        for _, sfx in ipairs({ "", "1", "2", "3" }) do Bar.Arm(b, sfx, s.macros and s.macros[sfx] or nil) end
        b.icon:SetTexture(s.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        b.icon:SetDesaturated(s.dim and true or false)
        b.count:SetText(s.count or "")
        b.tipTitle, b.tipLines = s.tipTitle, s.tipLines
        b:SetBackdropBorderColor(unpack(s.tint or UI.C.border))
        b:ClearAllPoints()
        local off = (i - 1) * (Bar.SIZE + Bar.GAP)
        if vertical then b:SetPoint("TOPLEFT", h, "TOPLEFT", 0, -off) else b:SetPoint("TOPLEFT", h, "TOPLEFT", off, 0) end
        b:Show()
        self.shown[s.key] = s
    end
    local n = math.max(1, #specs)
    local long = n * Bar.SIZE + (n - 1) * Bar.GAP
    if vertical then h:SetSize(Bar.SIZE, long) else h:SetSize(long, Bar.SIZE) end
    h:SetShown(#specs > 0)
    self:Place()
    return true
end

-- Hide everything (feature off). Out of combat only.
function Bar:Clear()
    return self:Apply({})
end

-- In combat: redraw counts only (attributes stay as they were).
function Bar:Counts(fn)
    for key, s in pairs(self.shown) do
        local b = self.cells[key]
        local c = fn(key, s)
        if b and c ~= nil then b.count:SetText(c) end
    end
end

function Bar:Shown() return self.shown end
