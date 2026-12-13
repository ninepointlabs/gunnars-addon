-- Safe readers for your own spells and auras.
--
-- Forever's addon restrictions hide aura details, cooldown lengths and unit
-- stats in combat (research/ADDON-SURVEY.md, section 3.3). Every read here is
-- pcall-wrapped and a secret value counts as "unknown" (nil), never compared.
-- Spells are checked by name (C_Spell.GetSpellInfo answers only for spells in
-- your spellbook) and by the rank-1 ids in Data/Hunter.lua through
-- C_SpellBook.IsSpellKnown (Forever API docs; the old globals are a fallback).
local _, ns = ...

local Spells = {}
ns.Spells = Spells

local function secret(v)
    return v ~= nil and issecretvalue ~= nil and issecretvalue(v)
end
Spells.IsSecret = secret

-- Do you know this spell (any rank)? `rec` is a Data.Spells record or a name.
function Spells.Known(rec)
    if type(rec) == "string" then rec = ns.Data.SpellByName[rec] or { name = rec } end
    if not rec then return false end
    for _, id in ipairs(rec.ids or {}) do
        if C_SpellBook and C_SpellBook.IsSpellKnown then
            local ok, known = pcall(C_SpellBook.IsSpellKnown, id)
            if ok and known == true then return true end
        end
        if IsPlayerSpell then
            local ok, known = pcall(IsPlayerSpell, id)
            if ok and known == true then return true end
        end
        if IsSpellKnown then
            local ok, known = pcall(IsSpellKnown, id)
            if ok and known == true then return true end
        end
    end
    if rec.name and C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, rec.name)
        if ok and type(info) == "table" and not secret(info.spellID) then return true end
    end
    return false
end

-- Spell icon by name or id (question mark when unknown).
function Spells.Icon(nameOrId)
    if C_Spell and C_Spell.GetSpellTexture and nameOrId then
        local ok, tex = pcall(C_Spell.GetSpellTexture, nameOrId)
        if ok and tex and not secret(tex) then return tex end
    end
    local rec = type(nameOrId) == "string" and ns.Data.SpellByName[nameOrId]
    if rec and rec.icon then return rec.icon end
    return "Interface\\Icons\\INV_Misc_QuestionMark"
end

-- An aura on you by name: aura data, false (not there) or nil (unknown/hidden).
function Spells.PlayerAura(name)
    if not name then return false end
    if C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName then
        local ok, data = pcall(C_UnitAuras.GetAuraDataBySpellName, "player", name, "HELPFUL")
        if not ok or secret(data) then return nil end
        if type(data) == "table" and secret(data.name) then return nil end
        return data or false
    end
    return nil
end

-- Which of `names` is on you: name, false (none) or nil (hidden right now).
function Spells.ActiveOf(names)
    for _, n in ipairs(names) do
        local a = Spells.PlayerAura(n)
        if a == nil then return nil end
        if a then return n end
    end
    return false
end
