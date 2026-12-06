-- Home: ammo, pet and food at a glance, then "Needs attention".
local _, ns = ...
local UI = ns.UI
local Items = ns.Items

local LEVEL_TEXT = {
    ok = { "Stocked", "good" }, low = { "Low", "warn" }, critical = { "Almost out", "bad" },
    out = { "Out", "bad" }, unknown = { "Hidden right now", "neutral" }, none = { "No ammo needed", "neutral" },
}

local function ammoCard(st)
    local open = function() UI.Select("ammo") end
    if not st.needs then
        local what = st.weapon and st.weapon.label and ("Your " .. st.weapon.label .. " needs no ammo.") or "No bow, gun or crossbow equipped."
        return { label = "Ammo", title = "No ammo needed", body = what, button = { label = "Ammo", onClick = open } }
    end
    local label = Items.AMMO_LABEL[st.needs]
    local title = st.mismatch and ("Wrong ammo for your " .. (st.weapon.label or "weapon")) or ((st.shots or 0) .. " " .. label)
    local body = {}
    if st.minutes then table.insert(body, ns.Ammo.FormatMinutes(st.minutes) .. " of combat at your pace") end
    if not st.rate then table.insert(body, "Shots-per-minute estimate after a few fights") end
    if st.capacity then table.insert(body, ("%s holds %d"):format(st.holder.name or Items.HOLDER[st.needs], st.capacity)) end
    return { label = "Ammo · " .. LEVEL_TEXT[st.level][1], title = title, body = table.concat(body, " · "),
        progress = st.capacity and { value = st.shots or 0, max = st.capacity } or nil,
        tint = (st.level == "low" and UI.C.warn) or ((st.level == "critical" or st.level == "out" or st.mismatch) and UI.C.bad) or nil,
        button = { label = "Ammo", onClick = open } }
end

local function petCard(pt)
    local open = function() UI.Select("pet") end
    if not pt.has then
        return { label = "Pet", title = "No pet with you", body = "Happiness and food warnings start when your pet is out.",
            button = { label = "Pet", onClick = open } }
    end
    local h = pt.happinessText or "?"
    return { label = "Pet · " .. (pt.name or ""), title = pt.dead and "Dead" or h,
        body = (pt.damagePct and ("Deals " .. pt.damagePct .. "% damage") or "") .. (pt.losingLoyalty and " · losing loyalty" or ""),
        tint = (pt.happiness == 1 or pt.dead or pt.losingLoyalty) and UI.C.bad or (pt.happiness == 2 and UI.C.warn or nil),
        button = { label = "Pet", onClick = open } }
end

local function foodCard(pt)
    local open = function() UI.Select("pet") end
    if not pt.has then
        return { label = "Pet food", title = "-", body = "Summon your pet to see what it eats.", button = { label = "Pet", onClick = open } }
    end
    return { label = "Pet food", title = pt.foodCount .. " in your bags",
        body = pt.best and ("Feed next: " .. (pt.best.name or "?")) or "Nothing your pet eats.",
        tint = pt.foodCount == 0 and UI.C.bad or (pt.lowFood and UI.C.warn or nil),
        button = { label = "Pet food", onClick = open } }
end

UI.RegisterPanel({
    key = "home", label = "Home",
    badge = function() return ns.Attention.Count() end,
    render = function(L, c)
        L:Title(("Welcome back, %s"):format(c.name or "Hunter"),
            ("Level %d %s %s"):format(c.level, c.race or "", c.class == "HUNTER" and "Hunter" or (c.class or "")))
        if c.class ~= "HUNTER" then
            L:Flag("This addon is made for Hunters. The ammo and pet screens stay quiet for other classes.")
        end
        local st, pt = ns.Ammo.State(), ns.Pet.State()
        L:CardRow({ ammoCard(st), petCard(pt), foodCard(pt) })

        L:Label("Needs attention")
        local list = ns.Attention.List(st, pt)
        for _, e in ipairs(list) do
            L:Row({ icon = e.icon, chip = { text = e.kind == "bad" and "Now" or (e.kind == "warn" and "Soon" or "Tip"), kind = e.kind == "info" and "info" or e.kind },
                title = e.title, sub = e.detail,
                button = e.open and { label = "Open", onClick = function() UI.Select(e.open[1], e.open[2]) end } or nil })
        end
        if #list == 0 then L:Row({ chip = { text = "All set", kind = "good" }, title = "Nothing needs your attention", sub = "Ammo, pet and food are fine. Good hunting." }) end
        L:Note("The same list shows in the small on-screen panel (Settings › General). Drag it to move it.")
        L:Note("Usage is learned from your ammo count before and after each fight. There's no combat log for addons in WoW Forever, so the estimate counts combat minutes, not travel time.")
    end,
})
