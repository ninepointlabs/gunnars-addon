-- Data check for Gunnar's Addon. Run from the repo root:  lua5.1 tools/check-data.lua
-- Validates Data/Hunter.lua (shape, ids, levels, sources, cross references) and
-- scans every addon file in the TOC plus the TOC itself for em or en dashes and
-- emoji (player-facing text stays plain). Exits 1 on any problem.
local problems = {}
local function bad(msg) table.insert(problems, msg) end

local ns = {}
local chunk = assert(loadfile("Data/Hunter.lua"))
chunk("GunnarsAddon", ns)
local D = ns.Data

local function isId(v) return type(v) == "number" and v > 0 and v == math.floor(v) end
local function checkSrc(where, src)
    if type(src) ~= "table" or #src == 0 then bad(where .. ": no sources") return end
    for _, k in ipairs(src) do
        if not D.Sources[k] then bad(where .. ": unknown source " .. tostring(k)) end
    end
end

-- Sources
for k, url in pairs(D.Sources) do
    if not tostring(k):match("^S%d+$") then bad("source key " .. tostring(k)) end
    if type(url) ~= "string" or not url:match("^https://") then bad("source " .. k .. " is not an https URL") end
end
if type(D.CHECKED) ~= "string" or not D.CHECKED:match("^%d%d%d%d%-%d%d%-%d%d$") then bad("CHECKED date") end

-- Spells
local KINDS = { shot = true, sting = true, trap = true, aspect = true, track = true, pet = true, melee = true, utility = true }
local FORBIDDEN = { ["Aspect of the Viper"] = true, ["Black Arrow"] = true, ["Enchanted Flare"] = true }
local names, ids = {}, {}
for i, s in ipairs(D.Spells) do
    local where = "Spells[" .. i .. "] " .. tostring(s.name)
    if type(s.name) ~= "string" or s.name == "" then bad(where .. ": name") end
    if names[s.name] then bad(where .. ": duplicate name") end
    names[s.name] = true
    if FORBIDDEN[s.name] then bad(where .. ": not on Forever's trainer (research/NOTES.md)") end
    if type(s.level) ~= "number" or s.level < 1 or s.level > 60 then bad(where .. ": level") end
    if type(s.ids) ~= "table" or #s.ids == 0 then bad(where .. ": ids") end
    for _, id in ipairs(s.ids or {}) do
        if not isId(id) then bad(where .. ": bad id " .. tostring(id)) end
        if ids[id] then bad(where .. ": id " .. id .. " also used by " .. ids[id]) end
        ids[id] = s.name
    end
    if not KINDS[s.kind] then bad(where .. ": kind " .. tostring(s.kind)) end
    if type(s.text) ~= "string" or #s.text < 10 then bad(where .. ": text") end
    checkSrc(where, s.src)
    if i > 1 and s.level < D.Spells[i - 1].level then bad(where .. ": not in level order") end
    if D.SpellByName[s.name] ~= s then bad(where .. ": SpellByName") end
end

-- Aspects and tracking refer to real spells of the right kind
for _, a in ipairs(D.Aspects) do
    local s = D.SpellByName[a.name]
    if not s or s.kind ~= "aspect" then bad("Aspects: " .. a.name .. " is not an aspect spell") end
    if type(a.when) ~= "string" or a.when == "" then bad("Aspects: " .. a.name .. " has no when") end
end
local combat = 0
for _, a in ipairs(D.Aspects) do if a.combat then combat = combat + 1 end end
if combat == 0 then bad("Aspects: no combat aspect") end
for _, t in ipairs(D.Tracking) do
    local s = D.SpellByName[t]
    if not s or s.kind ~= "track" then bad("Tracking: " .. t .. " is not a tracking spell") end
end
local trackCount = 0
for _, s in ipairs(D.Spells) do if s.kind == "track" then trackCount = trackCount + 1 end end
if trackCount ~= #D.Tracking then bad("Tracking: list and spells disagree") end

-- Ammo
local prev = 0
for i, t in ipairs(D.Ammo) do
    local where = "Ammo[" .. i .. "]"
    if t.level <= prev then bad(where .. ": levels must rise") end
    prev = t.level
    for _, k in ipairs({ "arrow", "bullet" }) do
        if not isId(t[k]) then bad(where .. ": " .. k .. " id") end
        if D.AmmoLevel[t[k]] ~= t.level then bad(where .. ": AmmoLevel for " .. tostring(t[k])) end
        if type(t[k .. "Name"]) ~= "string" then bad(where .. ": " .. k .. "Name") end
    end
    if type(t.dps) ~= "number" or type(t.where) ~= "string" then bad(where .. ": dps/where") end
    checkSrc(where, t.src)
end
for id, lvl in pairs(D.AmmoLevel) do
    if not isId(id) or type(lvl) ~= "number" or lvl < 1 or lvl > 60 then bad("AmmoLevel " .. tostring(id)) end
end

-- Quivers and pouches
for id, h in pairs(D.Holders) do
    local where = "Holders[" .. tostring(id) .. "]"
    if not isId(id) then bad(where .. ": id") end
    if h.kind ~= "arrow" and h.kind ~= "bullet" then bad(where .. ": kind") end
    if type(h.slots) ~= "number" or h.slots < 6 or h.slots > 18 then bad(where .. ": slots") end
    if type(h.haste) ~= "number" or h.haste < 10 or h.haste > 15 then bad(where .. ": haste") end
    if type(h.level) ~= "number" or h.level < 1 or h.level > 60 then bad(where .. ": level") end
    if type(h.name) ~= "string" then bad(where .. ": name") end
end
checkSrc("Holders", D.HoldersSrc)

-- Pet quest
local questIds = {}
for race, q in pairs(D.PetQuest) do
    local where = "PetQuest." .. race
    if type(q.giver) ~= "string" or type(q.where) ~= "string" then bad(where .. ": giver/where") end
    if #q.steps ~= 3 then bad(where .. ": three taming steps expected") end
    for _, s in ipairs(q.steps) do
        if type(s.beast) ~= "string" then bad(where .. ": beast") end
        if s.id ~= nil and not isId(s.id) then bad(where .. ": step id") end
        if s.id == nil and not q.unconfirmed then bad(where .. ": a step without an id must be marked unconfirmed") end
        if s.id and questIds[s.id] and questIds[s.id] ~= q then bad(where .. ": quest id " .. s.id .. " reused") end
        if s.id then questIds[s.id] = q end
    end
    if type(q.training) ~= "table" or type(q.training.who) ~= "string" then bad(where .. ": training") end
    checkSrc(where, q.src)
end

-- Consumables
local seen = {}
for kind, list in pairs(D.Consumables) do
    for id, lvl in pairs(list) do
        if not isId(id) then bad("Consumables." .. kind .. ": id " .. tostring(id)) end
        if seen[id] then bad("Consumables: " .. id .. " in both " .. seen[id] .. " and " .. kind) end
        seen[id] = kind
        if type(lvl) ~= "number" or lvl < 1 or lvl > 300 then bad("Consumables." .. kind .. ": level " .. tostring(lvl)) end
        if D.ConsumableSkip[id] then bad("Consumables: " .. id .. " is also in ConsumableSkip") end
    end
end
for _, k in ipairs({ "food", "drink", "bandage", "health", "mana" }) do
    if not D.Consumables[k] then bad("Consumables: no " .. k) end
end
checkSrc("Consumables", D.ConsumablesSrc)

-- Guides
if #D.Specs ~= 3 then bad("Specs: three expected") end
for _, s in ipairs(D.Specs) do
    for _, b in ipairs(s.buttons) do
        if not D.SpellByName[b] then bad("Specs." .. s.key .. ": button " .. b .. " is not a trainer spell") end
    end
    if #s.how < 2 then bad("Specs." .. s.key .. ": how") end
    checkSrc("Specs." .. s.key, s.src)
end
checkSrc("PetGuide", D.PetGuideSrc)
checkSrc("TrapGuide", D.TrapGuideSrc)
checkSrc("Weapons", D.WeaponsSrc)
for _, q in ipairs(D.ClassQuests) do checkSrc("ClassQuests." .. q.name, q.src) end
if not (D.WhatsNew[1] and D.WhatsNew[1].version) then bad("WhatsNew: empty") end

-- Plain text: no em/en dashes or emoji anywhere in the shipped addon.
local function scan(path)
    local f = io.open(path, "rb")
    if not f then bad("missing file " .. path) return end
    local src = f:read("*a")
    f:close()
    local n = 0
    for line in (src .. "\n"):gmatch("(.-)\n") do
        n = n + 1
        if line:find("\226\128\148", 1, true) then bad(path .. ":" .. n .. ": em dash") end
        if line:find("\226\128\147", 1, true) then bad(path .. ":" .. n .. ": en dash") end
        if line:find("[\240-\244]") then bad(path .. ":" .. n .. ": emoji or 4-byte character") end
    end
end
for _, toc in ipairs({ "GunnarsAddon.toc", "GunnarsAddon_Forever.toc" }) do
    scan(toc)
    for line in io.lines(toc) do
        if not line:match("^##") and line:match("%S") then scan((line:gsub("\\", "/"):gsub("%s+$", ""))) end
    end
end

local counts = ("%d spells, %d ammo tiers, %d quivers and pouches, %d pet quest chains, %d specs"):format(
    #D.Spells, #D.Ammo, (function() local n = 0 for _ in pairs(D.Holders) do n = n + 1 end return n end)(),
    (function() local n = 0 for _ in pairs(D.PetQuest) do n = n + 1 end return n end)(), #D.Specs)
if #problems > 0 then
    for _, p in ipairs(problems) do io.stderr:write("DATA " .. p .. "\n") end
    io.write(("check-data: %d problem(s) (%s)\n"):format(#problems, counts))
    os.exit(1)
end
io.write(("check-data: OK (%s)\n"):format(counts))
