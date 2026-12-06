-- Ammo: what you shoot, how much is left, how fast you use it, and whether it fits.
--
-- There is no combat log for addons in Forever and Auto Shot has no per-shot
-- event, so usage is learned from the ammo count before and after each fight
-- (shots per minute of combat). See docs/API-CHECK.md, gap 1.
local _, ns = ...
local Items = ns.Items

local Ammo = {}
ns.Ammo = Ammo

Ammo.DEFAULT_STACK = 200 -- classic arrow/bullet stack; the item's own stack size wins when readable
Ammo.MAX_FIGHTS = 30     -- fights kept for the usage estimate
Ammo.MIN_SECS = 3        -- shorter "fights" are ignored
Ammo.MIN_SAMPLE = 60     -- seconds of logged combat before an estimate is shown

local fight -- the fight in progress: { id, count, start }

local function cfg() return ns.db.char.ammo end

-- Equipped ammo id and count (nil when unreadable or none).
function Ammo.Equipped()
    local id = ns.Readable(GetInventoryItemID("player", Items.INVSLOT_AMMO))
    if not id then return nil, 0 end
    local count = ns.Readable(GetInventoryItemCount("player", Items.INVSLOT_AMMO))
    return id, count
end

-- Ammo in your bags, by kind and by item: { arrow = n, bullet = n, items = { [id] = { kind, count } } }.
function Ammo.BagAmmo()
    local out = { arrow = 0, bullet = 0, items = {} }
    Items.EachSlot(function(_, _, info)
        local kind = Items.AmmoKind(info.itemID)
        if kind then
            local n = info.stackCount or 1
            out[kind] = out[kind] + n
            local e = out.items[info.itemID] or { kind = kind, count = 0 }
            e.count = e.count + n
            out.items[info.itemID] = e
        end
    end)
    return out
end

-- Shots per minute of combat from the logged fights, or nil until there's enough.
function Ammo.Rate(fights)
    fights = fights or cfg().fights
    local shots, secs = 0, 0
    for _, f in ipairs(fights) do
        shots, secs = shots + (f.shots or 0), secs + (f.secs or 0)
    end
    if secs < Ammo.MIN_SAMPLE or shots <= 0 then return nil, secs end
    return shots / (secs / 60), secs
end

function Ammo.FightStart()
    if not ns.db then return end
    local id, count = Ammo.Equipped()
    fight = (id and count) and { id = id, count = count, start = GetTime() } or nil
end

-- Log the fight that just ended. Returns the record (tests use it) or nil.
function Ammo.FightEnd()
    if not fight or not ns.db then return nil end
    local f = fight
    fight = nil
    local id, count = Ammo.Equipped()
    local secs = GetTime() - f.start
    -- Different ammo, unreadable, more ammo than before (looted/bought): skip.
    if id ~= f.id or not count or count > f.count or secs < Ammo.MIN_SECS then return nil end
    local rec = { shots = f.count - count, secs = math.floor(secs + 0.5) }
    local list = cfg().fights
    table.insert(list, rec)
    while #list > Ammo.MAX_FIGHTS do table.remove(list, 1) end
    return rec
end

function Ammo.ResetUsage()
    cfg().fights = {}
    fight = nil
end

-- Full picture for the screens, the panel and the merchant nudge.
function Ammo.State()
    local st = { usesAmmo = UnitUsesAmmo and UnitUsesAmmo("player") and true or false }
    local wid = ns.Readable(GetInventoryItemID("player", Items.INVSLOT_RANGED))
    if wid then
        local info = Items.Info(wid)
        local w = Items.WeaponKind(info)
        st.weapon = { id = wid, name = info and info.name, kind = w and w.kind, label = w and w.label }
        st.needs = w and w.ammo
    end
    local aid, count = Ammo.Equipped()
    st.count = count
    if aid then
        local info = Items.Info(aid)
        st.ammo = { id = aid, name = info and info.name, kind = Items.AmmoKind(info), stack = info and info.stack, icon = info and info.icon }
    end
    st.bag = Ammo.BagAmmo()
    st.holders = Items.EquippedHolders()
    st.holder = st.holders[1]
    for _, h in ipairs(st.holders) do
        if st.needs and h.kind == st.needs then st.holder = h break end
    end
    st.stack = (st.ammo and st.ammo.stack and st.ammo.stack > 1 and st.ammo.stack) or Ammo.DEFAULT_STACK
    if st.holder and st.holder.kind == st.needs then st.capacity = st.holder.slots * st.stack end

    -- Problems.
    st.mismatch = st.needs and st.ammo and st.ammo.kind and st.ammo.kind ~= st.needs or false
    st.holderMismatch = st.needs and st.holder and st.holder.kind ~= st.needs or false
    st.noHolder = st.needs and #st.holders == 0 or false
    -- Right ammo sitting in bags while the slot is empty or wrong.
    st.canEquip = st.needs and (not st.ammo or st.mismatch) and st.bag[st.needs] > 0 or false

    st.rate, st.loggedSecs = Ammo.Rate()
    local shots = (not st.mismatch and st.count) or 0
    st.shots = st.needs and shots or nil
    if st.rate and st.shots then st.minutes = st.shots / st.rate end

    local c = cfg()
    if not st.needs then
        st.level = "none"
    elseif not st.count and st.ammo then
        st.level = "unknown"
    elseif shots <= 0 then
        st.level = "out"
    elseif shots <= c.criticalShots then
        st.level = "critical"
    elseif shots <= c.lowShots or (st.minutes and st.minutes < c.lowMinutes) then
        st.level = "low"
    else
        st.level = "ok"
    end
    return st
end

function Ammo.FormatMinutes(m)
    if not m then return nil end
    if m >= 90 then return ("about %d h"):format(math.floor(m / 60 + 0.5)) end
    if m >= 1 then return ("about %d min"):format(math.floor(m + 0.5)) end
    return "under a minute"
end

-- "1,240 shots · about 12 min of combat" style summary.
function Ammo.Summary(st)
    st = st or Ammo.State()
    if not st.needs then return nil end
    local parts = { (st.shots or 0) .. " shots" }
    if st.minutes then table.insert(parts, Ammo.FormatMinutes(st.minutes) .. " of combat") end
    return table.concat(parts, " · ")
end

-- How many of the right ammo to buy: fill the quiver/pouch, or (without one)
-- four stacks. Counts everything of that kind you already carry.
function Ammo.FillTarget(st)
    st = st or Ammo.State()
    if not st.needs then return 0 end
    local target = st.capacity or (st.stack * 4)
    return math.max(0, target - (st.bag[st.needs] or 0))
end
