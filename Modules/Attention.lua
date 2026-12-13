-- "Needs attention": one list for the panel, the Home screen and the minimap badge.
-- Each entry: { id, kind ("bad"|"warn"|"info"), title, detail, icon, open = { screen } }
local _, ns = ...
local Items = ns.Items

local Attention = {}
ns.Attention = Attention

local AMMO_ICON = "Interface\\Icons\\INV_Ammo_Arrow_01"
local BULLET_ICON = "Interface\\Icons\\INV_Ammo_Bullet_01"
local QUIVER_ICON = "Interface\\Icons\\INV_Misc_Quiver_09"

local function ammoIcon(st)
    if st.ammo and st.ammo.icon then return st.ammo.icon end
    return st.needs == "bullet" and BULLET_ICON or AMMO_ICON
end

-- A quiver/pouch in your bags (not equipped) that fits your weapon and has more
-- slots than the one you wear. { bag, slot, id, name, slots } or nil.
function Attention.HolderUpgrade(st)
    if not st.needs then return nil end
    local have = (st.holder and st.holder.kind == st.needs) and st.holder.slots or 0
    local best
    Items.EachSlot(function(bag, slot, info)
        if Items.HolderKind(info.itemID) == st.needs then
            local slots = Items.HolderSlots(bag, slot, info.itemID)
            if slots and slots > have and (not best or slots > best.slots) then
                local it = Items.Info(info.itemID)
                best = { bag = bag, slot = slot, id = info.itemID, name = it and it.name, slots = slots }
            end
        end
    end)
    return best
end

-- A quiver or pouch sold by bow and gun merchants with more slots than yours,
-- at your level (Data/Hunter.lua). { id, name, slots, where } or nil.
function Attention.VendorHolder(st, level)
    if not st.needs then return nil end
    level = level or UnitLevel("player") or 1
    local have = (st.holder and st.holder.kind == st.needs) and st.holder.slots or 0
    local best
    for id, h in pairs(ns.Data.Holders) do
        if h.kind == st.needs and h.level <= level and h.where and h.where:find("merchants", 1, true) and h.slots > have
            and (not best or h.slots > best.slots) then
            best = { id = id, name = h.name, slots = h.slots, where = h.where }
        end
    end
    return best
end

function Attention.List(ammo, pet, noReminders)
    local out = {}
    if not ns.db then return out end
    local function add(e) table.insert(out, e) end
    local F = ns.Features

    ammo = ammo or ns.Ammo.State()
    if ammo.needs and F.On("ammo") then
        local label = Items.AMMO_LABEL[ammo.needs]
        local wname = ammo.weapon and ammo.weapon.label or "weapon"
        if ammo.mismatch and ns.db.char.ammo.mismatch then
            add({ id = "wrongAmmo", kind = "bad", icon = ammoIcon(ammo), open = { "ammo" },
                title = ("Wrong ammo: your %s shoots %s"):format(wname, label),
                detail = (ammo.ammo and ammo.ammo.name or "Your ammo") .. " won't fire from it." ..
                    (ammo.bag[ammo.needs] > 0 and (" You have " .. ammo.bag[ammo.needs] .. " " .. label .. " in your bags: equip them.") or (" Buy " .. label .. ".")) })
        elseif not ammo.ammo and ammo.bag[ammo.needs] > 0 then
            add({ id = "equipAmmo", kind = "bad", icon = ammoIcon(ammo), open = { "ammo" },
                title = "No ammo equipped", detail = ("You carry %d %s: put them in the ammo slot (right-click them)."):format(ammo.bag[ammo.needs], label) })
        elseif ammo.level == "out" then
            add({ id = "ammoOut", kind = "bad", icon = ammoIcon(ammo), open = { "ammo" },
                title = "Out of " .. label, detail = "Your " .. wname .. " can't shoot. Buy " .. label .. " at a gunsmith, bowyer or general goods vendor." })
        elseif ammo.level == "critical" or ammo.level == "low" then
            add({ id = "ammoLow", kind = ammo.level == "critical" and "bad" or "warn", icon = ammoIcon(ammo), open = { "ammo" },
                title = (ammo.level == "critical" and "Almost out of " or "Low on ") .. label .. ": " .. ns.Ammo.Summary(ammo),
                detail = ("Head back to a vendor soon. Fill target: %d."):format(ammo.capacity or (ammo.stack * 4)) })
        end
        if ammo.holderMismatch and ammo.holder then
            add({ id = "wrongHolder", kind = "warn", icon = QUIVER_ICON, open = { "ammo" },
                title = ("Your %s needs an %s, not a %s"):format(wname, Items.HOLDER[ammo.needs], Items.HOLDER[ammo.holder.kind]),
                detail = (ammo.holder.name or "That bag") .. " only holds " .. Items.AMMO_LABEL[ammo.holder.kind] .. ", and its speed bonus doesn't help your " .. wname .. "." })
        end
        local up = Attention.HolderUpgrade(ammo)
        if up then
            add({ id = "holderUpgrade", kind = "info", icon = QUIVER_ICON, open = { "ammo" },
                title = ("%s upgrade in your bags: %s"):format(Items.HOLDER[ammo.needs]:gsub("^%l", string.upper), up.name or "?"),
                detail = ("%d slots vs %d now. Equip it in a bag slot."):format(up.slots, (ammo.holder and not ammo.holderMismatch) and ammo.holder.slots or 0) })
        elseif ammo.noHolder then
            add({ id = "noHolder", kind = "info", icon = QUIVER_ICON, open = { "ammo" },
                title = "No " .. Items.HOLDER[ammo.needs] .. " equipped",
                detail = "One holds more " .. label .. " and makes your ranged attacks faster. Weapon vendors sell them." })
        else
            local vh = not ammo.holderMismatch and Attention.VendorHolder(ammo)
            if vh then
                add({ id = "holderTier", kind = "info", icon = QUIVER_ICON, open = { "ammo" },
                    title = ("Bigger %s for your level: %s"):format(Items.HOLDER[ammo.needs], vh.name),
                    detail = ("%d slots vs %d now. %s sell it."):format(vh.slots, ammo.holder and ammo.holder.slots or 0, vh.where) })
            end
        end
        local tier = ns.Hunter.AmmoTier(ammo)
        if tier then
            add({ id = "ammoTier", kind = "info", icon = ammoIcon(ammo), open = { "ammo" },
                title = "Better " .. label .. " for your level: " .. tier.name,
                detail = ("Level %d ammo adds more damage to every shot. %s sell it."):format(tier.tier.level, tier.tier.where) })
        end
    end

    pet = pet or ns.Pet.State()
    if pet.has and F.On("petCare") then
        if pet.dead then
            add({ id = "petDead", kind = "bad", icon = ns.Pet.ICON, open = { "pet" }, title = (pet.name or "Your pet") .. " is dead", detail = "Revive Pet, then feed it." })
        else
            if pet.happiness == 1 then
                add({ id = "petUnhappy", kind = "bad", icon = ns.Pet.ICON, open = { "pet" },
                    title = (pet.name or "Your pet") .. " is unhappy: feed it now",
                    detail = "An unhappy pet does less damage" .. (pet.damagePct and (" (" .. pet.damagePct .. "% now)") or "") .. " and can leave you." })
            elseif pet.happiness == 2 then
                add({ id = "petContent", kind = "warn", icon = ns.Pet.ICON, open = { "pet" },
                    title = (pet.name or "Your pet") .. " is only content: feed it soon",
                    detail = "Feed before it turns unhappy" .. (pet.damagePct and (" (deals " .. pet.damagePct .. "% damage now)") or "") .. "." })
            end
            if pet.losingLoyalty then
                add({ id = "petLoyalty", kind = "bad", icon = ns.Pet.ICON, open = { "pet" },
                    title = (pet.name or "Your pet") .. " is losing loyalty", detail = "Keep it happy or it may leave you." })
            end
        end
        if pet.foodCount == 0 then
            add({ id = "noFood", kind = "bad", icon = ns.Pet.ICON, open = { "pet" },
                title = "No pet food in your bags", detail = "Your pet eats: " .. (#pet.diet > 0 and table.concat(pet.diet, ", ") or "?") .. "." })
        elseif pet.lowFood then
            add({ id = "lowFood", kind = "warn", icon = ns.Pet.ICON, open = { "pet" },
                title = ("Low on pet food: %d left"):format(pet.foodCount), detail = "Your pet eats: " .. (#pet.diet > 0 and table.concat(pet.diet, ", ") or "?") .. "." })
        end
    end
    if not noReminders then for _, e in ipairs(ns.Hunter.Reminders()) do add(e) end end
    return out
end

function Attention.Count()
    local n = 0
    for _, e in ipairs(Attention.List()) do if e.kind ~= "info" then n = n + 1 end end
    return n
end
