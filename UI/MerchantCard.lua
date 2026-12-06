-- Restock card next to the merchant window: the ammo and pet food this vendor
-- sells, and how much to buy. Optional Buy buttons (one click = one purchase).
-- Also the "you sold a protected item" Buy back prompt.
local _, ns = ...
local UI = ns.UI
local Items = ns.Items

local Card = {}
ns.MerchantCard = Card

local f

local function build()
    if f then return f end
    f = CreateFrame("Frame", "GunnarsAddonMerchantCard", UIParent, "BackdropTemplate")
    f:SetSize(280, 120)
    f:SetFrameStrata("HIGH")
    UI.Backdrop(f, UI.C.bg, UI.C.border)
    f.title = UI.Text(f, 12, ns.ACCENT)
    f.title:SetPoint("TOPLEFT", 12, -10)
    f.title:SetText("GUNNAR'S RESTOCK")
    f.rows = {}
    for i = 1, 2 do
        local r = {}
        r.icon = f:CreateTexture(nil, "ARTWORK")
        r.icon:SetSize(28, 28)
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        r.name = UI.Text(f, 12)
        r.name:SetWidth(222)
        r.sub = UI.Text(f, 11, UI.C.dim)
        r.sub:SetWidth(222)
        r.buy = UI.Button(f, "Buy", 110, 22)
        f.rows[i] = r
    end
    f.note = UI.Text(f, 11, UI.C.dim)
    f.note:SetWidth(256)
    f:Hide()
    return f
end

-- Pure view model (tests read it): rows { kind, item, qty, cost, title, sub, canBuy } and a note.
function Card.View()
    local list = ns.Merchant.Scan()
    local ammo, pet = ns.Ammo.State(), ns.Pet.State()
    local s = ns.Merchant.Suggest(list, ammo, pet)
    local rows = {}
    if s.ammo then
        local a = s.ammo
        local label = Items.AMMO_LABEL[ammo.needs]
        table.insert(rows, { kind = "ammo", item = a.item, qty = a.qty, cost = a.cost,
            title = a.item.name, canBuy = a.qty > 0,
            sub = a.qty > 0 and ("You have %d %s, target %d: buy %d (%s)"):format(a.have, label, a.target, a.qty, Items.Money(a.cost))
                or ("You have %d %s: full."):format(a.have, label) })
    end
    if s.food then
        local fd = s.food
        table.insert(rows, { kind = "food", item = fd.item, qty = fd.qty, cost = fd.cost,
            title = fd.item.name .. " · your pet eats this", canBuy = fd.qty > 0,
            sub = fd.qty > 0 and ("You have %d pet food, target %d: buy %d (%s)"):format(fd.have, fd.target, fd.qty, Items.Money(fd.cost))
                or ("You have %d pet food: enough."):format(fd.have) })
    end
    local note
    local wrong = 0
    for _, it in ipairs(list) do if it.kind ~= "food" and it.kind ~= ammo.needs then wrong = wrong + 1 end end
    if wrong > 0 and ammo.needs then note = ("Also sells %s, which your %s can't shoot."):format(ammo.needs == "arrow" and "bullets" or "arrows", ammo.weapon and ammo.weapon.label or "weapon") end
    return rows, note
end

function Card.Refresh()
    if not ns.db or not ns.Merchant.open then if f then f:Hide() end return end
    if not ns.db.char.merchant.nudge then if f then f:Hide() end return end
    build()
    local rows, note = Card.View()
    if #rows == 0 and not note then f:Hide() return end
    local y = -30
    for i, r in ipairs(f.rows) do
        local v = rows[i]
        if v then
            r.icon:SetTexture((C_Item.GetItemIconByID and C_Item.GetItemIconByID(v.item.id)) or "Interface\\Icons\\INV_Misc_QuestionMark")
            r.icon:ClearAllPoints()
            r.icon:SetPoint("TOPLEFT", 12, y)
            r.name:ClearAllPoints()
            r.name:SetPoint("TOPLEFT", 46, y)
            r.name:SetText(v.title)
            r.sub:ClearAllPoints()
            r.sub:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -2)
            r.sub:SetText(v.sub)
            r.icon:Show() r.name:Show() r.sub:Show()
            local h = math.max(30, r.name:GetStringHeight() + 2 + r.sub:GetStringHeight())
            y = y - h - 4
            if ns.db.char.merchant.oneClick and v.canBuy then
                r.buy.label:SetText(("Buy %d"):format(v.qty))
                r.buy:SetScript("OnClick", function()
                    local idx, qty = v.item.index, v.qty
                    if ns.Merchant.Buy(idx, qty) > 0 then
                        ns.Print(("Bought %d %s."):format(qty, v.item.name))
                    end
                    C_Timer.After(0.6, Card.Refresh)
                end)
                r.buy:ClearAllPoints()
                r.buy:SetPoint("TOPLEFT", 46, y)
                r.buy:Show()
                y = y - 26
            else
                r.buy:Hide()
            end
            y = y - 6
        else
            r.icon:Hide() r.name:Hide() r.sub:Hide() r.buy:Hide()
        end
    end
    f.note:ClearAllPoints()
    f.note:SetPoint("TOPLEFT", 12, y)
    f.note:SetText(note or "")
    if note then y = y - f.note:GetStringHeight() - 4 end
    f:SetHeight(-y + 8)
    f:ClearAllPoints()
    if MerchantFrame then f:SetPoint("TOPLEFT", MerchantFrame, "TOPRIGHT", 6, 0) else f:SetPoint("CENTER") end
    f:Show()
end

function Card.Hide()
    if f then f:Hide() end
end

-- "You sold a protected item": Buy back prompt.
StaticPopupDialogs["GUNNARS_ADDON_BUYBACK"] = {
    text = "Gunnar's Addon: you just sold %s, which is protected (%s).\n\nBuy it back?",
    button1 = "Buy back",
    button2 = "Keep it sold",
    OnAccept = function(_, data)
        if not ns.Protect.BuyBack(data) then ns.Print("It's no longer in the buyback list.") end
    end,
    timeout = 0, whileDead = false, hideOnEscape = true, showAlert = true, preferredIndex = 3,
}

ns.On("PROTECTED_SOLD", function(hit)
    StaticPopup_Show("GUNNARS_ADDON_BUYBACK", hit.link, hit.reason, hit)
end)
