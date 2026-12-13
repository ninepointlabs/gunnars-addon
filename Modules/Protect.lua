-- Item protection: ammo, quivers/pouches and pet food (plus anything you lock by hand).
--
-- What an addon can and can't do here (docs/API-CHECK.md, gaps 3 and 4):
--   * Selling can't be cancelled without breaking Blizzard's bag frame. When a
--     protected item lands in the buyback list, the addon says so at once and
--     offers a one-click "Buy back".
--   * Deleting: when Blizzard asks "Delete X?" for a protected item, the addon
--     closes that dialog, puts the item back and asks you first. If you allow it,
--     drag it out again within a minute. The addon never deletes anything itself.
--   * Other addons (junk sellers, bag sorters) can ask GunnarsAddon_IsProtected.
--   * Blizzard's Sell All Junk only sells grey items, so it never touches these.
local _, ns = ...
local Items = ns.Items

local Protect = {}
ns.Protect = Protect

Protect.BYPASS_SECS = 60
Protect.DELETE_DIALOGS = { DELETE_ITEM = true, DELETE_GOOD_ITEM = true, DELETE_QUEST_ITEM = true, DELETE_GOOD_QUEST_ITEM = true }

local bypass = {}     -- itemID -> GetTime() until which a delete is allowed
Protect.bypass = bypass
local lastBuyback     -- "n|link" of the newest buyback entry we've seen

local function cfg() return ns.db.char.protect end

-- Why an item is protected ("ammo", "quiver or pouch", "pet food", "locked by you"), or nil.
function Protect.Reason(id)
    if not id or not ns.db or not ns.Features.On("protection") then return nil end
    local c = cfg()
    if c.items[id] then return "locked by you" end
    local t = Items.Instant(id)
    if not t then return nil end
    if c.ammo and Items.AmmoKind(t) then return "ammo" end
    if c.quiver and Items.HolderKind(t) then return "quiver or pouch" end
    if c.petFood and ns.Pet.Has() and C_PetInfo and C_PetInfo.CanPetEatItem and ns.Readable(C_PetInfo.CanPetEatItem(id)) then
        return "pet food"
    end
    return nil
end

function Protect.IsItemProtected(id)
    return Protect.Reason(id) ~= nil
end

function Protect.IsSlotProtected(bag, slot)
    local info = C_Container.GetContainerItemInfo(bag, slot)
    return info and info.itemID and Protect.IsItemProtected(info.itemID) or false
end

function Protect.Lock(id, on)
    if not id then return end
    cfg().items[id] = on and true or nil
    ns.Fire("PROTECTION_CHANGED")
end

-- Public checks for other addons (junk sellers, bag sorters).
function GunnarsAddon_IsProtected(bag, slot)
    if ns.disabled or not ns.db then return false end
    return Protect.IsSlotProtected(bag, slot)
end

function GunnarsAddon_IsItemProtected(itemID)
    if ns.disabled or not ns.db then return false end
    return Protect.IsItemProtected(itemID)
end

----------------------------------------------------------------------------
-- Delete guard
----------------------------------------------------------------------------
local function itemFromDialog(data)
    if data and data.itemGUID and C_Item.GetItemIDByGUID then
        local id = ns.Readable(C_Item.GetItemIDByGUID(data.itemGUID))
        if id then return id end
    end
    local kind, id = GetCursorInfo()
    if kind == "item" then return id end
    return nil
end

function Protect.AllowDelete(id)
    bypass[id] = GetTime() + Protect.BYPASS_SECS
end

-- Post-hook for StaticPopup_Show. Returns true when it stepped in (tests use it).
function Protect.OnPopup(which, _, _, data)
    if not ns.db or not cfg().deleteGuard or not Protect.DELETE_DIALOGS[which] then return false end
    local id = itemFromDialog(data)
    local reason = Protect.Reason(id)
    if not reason then return false end
    if bypass[id] and bypass[id] > GetTime() then
        bypass[id] = nil -- one delete per "Allow"
        return false
    end
    StaticPopup_Hide(which)
    ClearCursor()
    local info = Items.Info(id)
    StaticPopup_Show("GUNNARS_ADDON_PROTECTED_DELETE", info and info.name or "This item", reason, { id = id })
    return true
end

StaticPopupDialogs["GUNNARS_ADDON_PROTECTED_DELETE"] = {
    text = "Gunnar's Addon: %s is protected (%s).\n\nAllow deleting it? Then drag it out again within a minute.",
    button1 = "Allow delete",
    button2 = "Keep it",
    OnAccept = function(_, data)
        if data and data.id then
            Protect.AllowDelete(data.id)
            ns.Print("Delete allowed for one minute. Drag the item out of your bag again to delete it.")
        end
    end,
    timeout = 0, whileDead = true, hideOnEscape = true, showAlert = true, preferredIndex = 3,
}

----------------------------------------------------------------------------
-- Sell guard: watch the buyback list.
----------------------------------------------------------------------------
local function newestBuyback()
    local n = GetNumBuybackItems and GetNumBuybackItems() or 0
    if n <= 0 then return nil end
    local link = GetBuybackItemLink(n)
    return n, link
end

-- Remember what's there now (MERCHANT_SHOW), so old sales don't alert.
function Protect.SnapshotBuyback()
    local n, link = newestBuyback()
    lastBuyback = n and (n .. "|" .. tostring(link)) or nil
end

-- MERCHANT_UPDATE: a new newest entry that's protected -> alert with Buy back.
-- Returns { index, link, reason } when it alerts (tests use it).
function Protect.CheckBuyback()
    if not ns.db or not cfg().sellGuard then return nil end
    local n, link = newestBuyback()
    local key = n and (n .. "|" .. tostring(link)) or nil
    if key == lastBuyback then return nil end
    lastBuyback = key
    if not n or not link then return nil end
    local id = tonumber(tostring(link):match("item:(%d+)"))
    local reason = Protect.Reason(id)
    if not reason then return nil end
    local hit = { index = n, link = link, reason = reason, id = id }
    ns.Fire("PROTECTED_SOLD", hit)
    return hit
end

-- Buy back the newest entry if it's still the one we flagged. Call from a click.
function Protect.BuyBack(hit)
    if not hit then return false end
    for i = GetNumBuybackItems() or 0, 1, -1 do
        if GetBuybackItemLink(i) == hit.link then
            BuybackItem(i)
            return true
        end
    end
    return false
end

----------------------------------------------------------------------------
-- Blizzard Clean Up: optionally mark the quiver's bag "Ignore this bag".
----------------------------------------------------------------------------
function Protect.ApplyCleanUpFlag(on)
    if on == nil then on = cfg().ignoreQuiverInCleanUp end
    if not (C_Container.SetBagSlotFlag and Enum and Enum.BagSlotFlags and Enum.BagSlotFlags.DisableAutoSort) then return 0 end
    local n = 0
    for _, h in ipairs(Items.EquippedHolders()) do
        C_Container.SetBagSlotFlag(h.bag, Enum.BagSlotFlags.DisableAutoSort, on and true or false)
        n = n + 1
    end
    return n
end

----------------------------------------------------------------------------
-- Tooltip line and install
----------------------------------------------------------------------------
local function onTooltip(tooltip, data)
    if not ns.db or not ns.Features.On("tooltips") or tooltip ~= GameTooltip then return end
    local id = data and ns.Readable(data.id)
    local reason = Protect.Reason(id)
    if reason then tooltip:AddLine("|cffaad372Protected by Gunnar's Addon|r (" .. reason .. ")") end
end
Protect.OnTooltip = onTooltip

function Protect.Install()
    if Protect.installed then return end
    Protect.installed = true
    hooksecurefunc("StaticPopup_Show", function(...) pcall(Protect.OnPopup, ...) end)
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, onTooltip)
    end
end
