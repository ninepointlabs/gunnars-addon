-- Hunter data for Gunnar's Addon v0.2.0, hand-written from research/NOTES.md.
-- Every row names its sources (keys of Data.Sources, the same numbers as
-- research/sources.md). `unconfirmed = true` marks a single-source claim.
-- tools/check-data.lua validates this file (ids, levels, sources, plain text).
--
-- Rules from the research: spells are resolved by name at runtime (only rank 1
-- ids were verified); amounts (health, mana) are never stored because Forever
-- changed them, the addon reads the tooltip; no Aspect of the Viper, Black Arrow
-- or Enchanted Flare (not on Forever's trainer, research/NOTES.md 5 and 8).
local _, ns = ...

local D = {}
ns.Data = D

D.CHECKED = "2026-12-12"

D.Sources = {
    S1 = "https://us.forums.blizzard.com/en/wow/t/wow-forever-beta-development-notes/2360696",
    S2 = "https://worldofwarcraft.blizzard.com/en-us/news/24315281/",
    S3 = "https://worldofwarcraft.blizzard.com/news/24301515",
    S4 = "https://worldofwarcraft.blizzard.com/en-us/news/24304075/create-the-hero-you-want-to-be-in-world-of-warcraft-forever",
    S5 = "https://nether.wowhead.com/tooltip/spell/75?dataEnv=16",
    S6 = "https://nether.wowhead.com/tooltip/spell/75?dataEnv=4",
    S7 = "https://nether.wowhead.com/tooltip/item/2512?dataEnv=16",
    S8 = "https://nether.wowhead.com/tooltip/item/2512?dataEnv=4",
    S9 = "https://nether.wowhead.com/tooltip/quest/6064?dataEnv=16",
    S10 = "https://www.method.gg/wow-forever/all-class-spells/hunter",
    S11 = "https://warcraft.wiki.gg/wiki/Hunter_abilities_(Forever)",
    S12 = "https://static.icy-veins.com/r2/icydb/wowf/talents/71309-de92effd/hunter.json",
    S13 = "https://conquestcapped.com/guides/wow-forever/wow-forever-hunter-pets/",
    S14 = "https://conquestcapped.com/guides/wow-forever/hunter-class-quests/",
    S15 = "https://conquestcapped.com/guides/wow-forever/wow-forever-hunter-overview/",
    S16 = "https://www.wowhead.com/forever/guide/classes/hunter/beast-mastery/rotation-cooldowns-pve-dps",
    S17 = "https://www.wowhead.com/forever/guide/classes/hunter/beast-mastery/dps-leveling-tips",
    S18 = "https://www.icy-veins.com/wow-forever/beast-mastery-hunter-leveling",
    S20 = "https://timesaver.gg/guides/wow-forever/hunter/pets",
    S21 = "https://warcraftmaps.com/answers/where-to-buy-arrows-and-bullets",
    S22 = "https://www.warcrafttavern.com/forever/guides/hunter-leveling/",
    S24 = "https://urgametips.com/wow-forever/professions/leatherworking/quivers-ammo-pouches/",
    S27 = "https://warcraft.wiki.gg/wiki/Dead_zone",
    S28 = "https://warcraft.wiki.gg/wiki/Auto_Shot",
    S30 = "https://warcraft.wiki.gg/wiki/Loyalty",
    S31 = "https://warcraft.wiki.gg/wiki/Training_point",
}

----------------------------------------------------------------------------
-- Trainer spells: level = rank 1 "Requires level", ids = rank 1 (S5, S6).
-- kind: shot, sting, trap, aspect, track, pet, melee, utility
----------------------------------------------------------------------------
D.Spells = {
    { name = "Auto Shot", level = 1, ids = { 75 }, kind = "shot", text = "Keeps shooting your target, 8 to 35 yards. Stand still for it.", src = { "S5", "S6" } },
    { name = "Raptor Strike", level = 1, ids = { 2973 }, kind = "melee", text = "Your next melee swing hits harder.", src = { "S5", "S6" } },
    { name = "Track Beasts", level = 1, ids = { 1494 }, kind = "track", text = "Shows beasts on the minimap.", src = { "S5", "S6" } },
    { name = "Serpent Sting", level = 4, ids = { 1978 }, kind = "sting", text = "Nature damage over 15 seconds.", src = { "S5", "S6" } },
    { name = "Aspect of the Monkey", level = 4, ids = { 13163 }, kind = "aspect", text = "More dodge. Your aspect before 10, or when a mob is hitting you.", src = { "S5", "S6" } },
    { name = "Arcane Shot", level = 6, ids = { 3044 }, kind = "shot", text = "Instant Arcane damage, 6 second cooldown.", src = { "S5", "S6" } },
    { name = "Hunter's Mark", level = 6, ids = { 1130 }, kind = "utility", text = "Everyone hits the marked target harder with ranged attacks. Put it on first.", src = { "S5", "S6" } },
    { name = "Concussive Shot", level = 8, ids = { 5116 }, kind = "shot", text = "Slows the target 50% for 4 seconds. Use it to keep a mob away.", src = { "S5", "S6" } },
    { name = "Aspect of the Hawk", level = 10, ids = { 13165 }, kind = "aspect", text = "More ranged attack power. Your aspect for every fight from 10.", src = { "S5", "S6", "S1" } },
    { name = "Track Humanoids", level = 10, ids = { 19883 }, kind = "track", text = "Shows humanoids on the minimap.", src = { "S5", "S6" } },
    { name = "Call Pet", level = 10, ids = { 883 }, kind = "pet", text = "Summons your pet.", src = { "S5", "S6", "S11" } },
    { name = "Dismiss Pet", level = 10, ids = { 2641 }, kind = "pet", text = "Sends your pet away. Costs it some happiness.", src = { "S5", "S6" } },
    { name = "Revive Pet", level = 10, ids = { 982 }, kind = "pet", text = "Brings a dead pet back, 10 second cast.", src = { "S5", "S6" } },
    { name = "Tame Beast", level = 10, ids = { 1515 }, kind = "pet", text = "Tames a beast up to your level. A long channel: the beast attacks you the whole time.", src = { "S5", "S1" } },
    { name = "Feed Pet", level = 10, ids = { 6991 }, kind = "pet", text = "Feeds your pet the food you pick. Raises happiness.", src = { "S5", "S6" } },
    { name = "Beast Training", level = 10, ids = { 5149 }, kind = "pet", text = "Teaches your pet skills it learned from wild beasts.", src = { "S5", "S6" } },
    { name = "Wing Clip", level = 12, ids = { 2974 }, kind = "melee", text = "Melee hit that slows the target 50% for 10 seconds.", src = { "S5", "S6" } },
    { name = "Distracting Shot", level = 12, ids = { 20736 }, kind = "shot", text = "Pulls the target's attention to you.", src = { "S5", "S6" } },
    { name = "Mend Pet", level = 12, ids = { 136 }, kind = "pet", text = "Heals your pet while you channel.", src = { "S5", "S6", "S2" } },
    { name = "Eagle Eye", level = 14, ids = { 6197 }, kind = "utility", text = "Look far away for a minute.", src = { "S5", "S6" } },
    { name = "Scare Beast", level = 14, ids = { 1513 }, kind = "utility", text = "Fears a beast for up to 10 seconds.", src = { "S5", "S6" } },
    { name = "Eyes of the Beast", level = 14, ids = { 1002 }, kind = "pet", text = "Control your pet directly.", src = { "S5", "S6" } },
    { name = "Immolation Trap", level = 16, ids = { 13795 }, kind = "trap", text = "Fire trap: burns the first enemy that steps on it. Works in combat on Forever.", src = { "S5", "S1" } },
    { name = "Mongoose Bite", level = 16, ids = { 1495 }, kind = "melee", text = "Strong melee hit, usable after you dodge.", src = { "S5", "S6" } },
    { name = "Multi-Shot", level = 18, ids = { 2643 }, kind = "shot", text = "Hits up to three targets. Shares a cooldown with Aimed Shot on Forever.", src = { "S5", "S1" } },
    { name = "Track Undead", level = 18, ids = { 19884 }, kind = "track", text = "Shows undead on the minimap.", src = { "S5", "S6" } },
    { name = "Aimed Shot", level = 20, ids = { 19434 }, kind = "shot", text = "A short cast for a big shot. A trainer spell at 20 on Forever (a talent in Classic).", src = { "S5", "S11" } },
    { name = "Aspect of the Cheetah", level = 20, ids = { 5118 }, kind = "aspect", text = "Run 30% faster. Travel only: one hit dazes you.", src = { "S5", "S6" } },
    { name = "Freezing Trap", level = 20, ids = { 1499 }, kind = "trap", text = "Freezes the first enemy that steps on it. Damage breaks it.", src = { "S5", "S1" } },
    { name = "Disengage", level = 20, ids = { 781 }, kind = "melee", text = "Lowers your threat in melee range.", src = { "S5", "S1" } },
    { name = "Scorpid Sting", level = 22, ids = { 3043 }, kind = "sting", text = "Lowers the target's chance to hit.", src = { "S5" } },
    { name = "Beast Lore", level = 24, ids = { 1462 }, kind = "pet", text = "Shows a beast's health, damage and diet.", src = { "S5", "S6" } },
    { name = "Track Hidden", level = 24, ids = { 19885 }, kind = "track", text = "Shows stealthed and hidden units on the minimap.", src = { "S5", "S6" } },
    { name = "Rapid Fire", level = 26, ids = { 3045 }, kind = "utility", text = "Shoot 40% faster for 15 seconds. Long cooldown: save it for hard fights.", src = { "S5", "S6" } },
    { name = "Track Elementals", level = 26, ids = { 19880 }, kind = "track", text = "Shows elementals on the minimap.", src = { "S5", "S6" } },
    { name = "Frost Trap", level = 28, ids = { 13809 }, kind = "trap", text = "A patch of ice that slows enemies.", src = { "S5", "S1" } },
    { name = "Feign Death", level = 30, ids = { 5384 }, kind = "utility", text = "Play dead so enemies may leave you alone.", src = { "S5", "S6" } },
    { name = "Aspect of the Beast", level = 30, ids = { 13161 }, kind = "aspect", text = "You can't be tracked. On Forever it also adds melee attack power.", src = { "S5" } },
    { name = "Flare", level = 32, ids = { 1543 }, kind = "utility", text = "Reveals stealthed enemies nearby.", src = { "S5", "S6" } },
    { name = "Track Demons", level = 32, ids = { 19878 }, kind = "track", text = "Shows demons on the minimap.", src = { "S5", "S6" } },
    { name = "Explosive Trap", level = 34, ids = { 13813 }, kind = "trap", text = "Fire damage to every enemy near the trap.", src = { "S5", "S2" } },
    { name = "Viper Sting", level = 36, ids = { 3034 }, kind = "sting", text = "Drains the target's mana.", src = { "S5" } },
    { name = "Aspect of the Pack", level = 40, ids = { 13159 }, kind = "aspect", text = "Your group runs faster. Hits daze, so travel only.", src = { "S5", "S6" } },
    { name = "Track Giants", level = 40, ids = { 19882 }, kind = "track", text = "Shows giants on the minimap.", src = { "S5", "S6" } },
    { name = "Volley", level = 40, ids = { 1510 }, kind = "shot", text = "Channel arrows onto an area. 30 second cooldown on Forever.", src = { "S5", "S2" } },
    { name = "Aspect of the Wild", level = 46, ids = { 20043 }, kind = "aspect", text = "Nature resistance for your group.", src = { "S5", "S6" } },
    { name = "Track Dragonkin", level = 50, ids = { 19879 }, kind = "track", text = "Shows dragonkin on the minimap.", src = { "S5", "S6" } },
    { name = "Tranquilizing Shot", level = 60, ids = { 19801 }, kind = "shot", text = "Removes a Frenzy from an enemy.", src = { "S5", "S6" } },
}

D.SpellByName = {}
for _, s in ipairs(D.Spells) do D.SpellByName[s.name] = s end

----------------------------------------------------------------------------
-- Aspects: best combat aspect first. travel = dazes when hit.
----------------------------------------------------------------------------
D.Aspects = {
    { name = "Aspect of the Hawk", combat = true, when = "Every fight from level 10: more ranged attack power." },
    { name = "Aspect of the Monkey", combat = true, when = "Before 10, or when a mob is on you: more dodge." },
    { name = "Aspect of the Cheetah", travel = true, when = "Running between fights. One hit dazes you, so switch before you pull." },
    { name = "Aspect of the Pack", travel = true, when = "Group travel. Dazes like Cheetah." },
    { name = "Aspect of the Beast", when = "Rare: you can't be tracked, and Forever adds melee attack power." },
    { name = "Aspect of the Wild", when = "Fights with lots of Nature damage." },
}
D.ASPECT_NAMES = {}
for _, a in ipairs(D.Aspects) do table.insert(D.ASPECT_NAMES, a.name) end

-- Tracking spells in level order.
D.Tracking = { "Track Beasts", "Track Humanoids", "Track Undead", "Track Hidden", "Track Elementals", "Track Demons", "Track Giants", "Track Dragonkin" }

----------------------------------------------------------------------------
-- Vendor ammo tiers (S7, S8, S21). level = required level, dps added.
----------------------------------------------------------------------------
D.Ammo = {
    { level = 1, arrow = 2512, arrowName = "Rough Arrow", bullet = 2516, bulletName = "Light Shot", dps = 1.5, where = "General goods vendors", src = { "S7", "S8", "S21" } },
    { level = 10, arrow = 2515, arrowName = "Sharp Arrow", bullet = 2519, bulletName = "Heavy Shot", dps = 3.5, where = "Bow and gun merchants, most general goods vendors", src = { "S7", "S8", "S21" } },
    { level = 25, arrow = 3030, arrowName = "Razor Arrow", bullet = 3033, bulletName = "Solid Shot", dps = 7.5, where = "Bow and gun merchants", src = { "S7", "S8", "S21" } },
    { level = 40, arrow = 11285, arrowName = "Jagged Arrow", bullet = 11284, bulletName = "Accurate Slugs", dps = 13, where = "Capital city and some town vendors", src = { "S7", "S8", "S21" } },
}
-- Ammo id -> required level, for every known projectile (vendor, crafted, PvP).
D.AmmoLevel = {
    [2512] = 1, [2516] = 1, [2515] = 10, [2519] = 10, [3030] = 25, [3033] = 25, [11285] = 40, [11284] = 40,
    [19316] = 51, [19317] = 51, [18042] = 52, [15997] = 52,
    [8067] = 5, [8068] = 15, [8069] = 30, [10512] = 37, [10513] = 44,
}

----------------------------------------------------------------------------
-- Quivers (kind arrow) and ammo pouches (kind bullet), S7 S8 S24.
----------------------------------------------------------------------------
D.Holders = {
    [2101] = { name = "Light Quiver", kind = "arrow", level = 1, slots = 6, haste = 10 },
    [2102] = { name = "Small Ammo Pouch", kind = "bullet", level = 1, slots = 6, haste = 10 },
    [5439] = { name = "Small Quiver", kind = "arrow", level = 1, slots = 8, haste = 10 },
    [5441] = { name = "Small Shot Pouch", kind = "bullet", level = 1, slots = 8, haste = 10 },
    [7278] = { name = "Light Leather Quiver", kind = "arrow", level = 1, slots = 8, haste = 10, where = "Leatherworking" },
    [7279] = { name = "Small Leather Ammo Pouch", kind = "bullet", level = 1, slots = 8, haste = 10, where = "Leatherworking" },
    [11362] = { name = "Medium Quiver", kind = "arrow", level = 10, slots = 10, haste = 10, where = "Bow merchants" },
    [11363] = { name = "Medium Shot Pouch", kind = "bullet", level = 10, slots = 10, haste = 10, where = "Gun merchants" },
    [3573] = { name = "Hunting Quiver", kind = "arrow", level = 1, slots = 10, haste = 10, where = "Quest reward" },
    [3574] = { name = "Hunting Ammo Sack", kind = "bullet", level = 1, slots = 10, haste = 10, where = "Quest reward" },
    [3605] = { name = "Quiver of the Night Watch", kind = "arrow", level = 1, slots = 12, haste = 11, where = "Duskwood quest" },
    [3604] = { name = "Bandolier of the Night Watch", kind = "bullet", level = 1, slots = 12, haste = 11, where = "Duskwood quest" },
    [7371] = { name = "Heavy Quiver", kind = "arrow", level = 30, slots = 14, haste = 12, where = "Leatherworking 150" },
    [7372] = { name = "Heavy Leather Ammo Pouch", kind = "bullet", level = 30, slots = 14, haste = 12, where = "Leatherworking 150" },
    [8217] = { name = "Quickdraw Quiver", kind = "arrow", level = 40, slots = 16, haste = 13, where = "Leatherworking 225" },
    [8218] = { name = "Thick Leather Ammo Pouch", kind = "bullet", level = 40, slots = 16, haste = 13, where = "Leatherworking 225" },
    [19319] = { name = "Harpy Hide Quiver", kind = "arrow", level = 55, slots = 16, haste = 15, where = "Alterac Valley, Revered" },
    [19320] = { name = "Gnoll Skin Bandolier", kind = "bullet", level = 55, slots = 16, haste = 15, where = "Alterac Valley, Revered" },
    [18714] = { name = "Ancient Sinew Wrapped Lamina", kind = "arrow", level = 60, slots = 18, haste = 15, where = "Rhok'delar chain" },
}
D.HoldersSrc = { "S7", "S8", "S24" }

----------------------------------------------------------------------------
-- The level 10 pet quest, per race (S9 quest data; tame order from S14).
-- steps: quest ids in order. Human and Skyborne have no verified ids.
----------------------------------------------------------------------------
D.PetQuest = {
    Dwarf = { giver = "Grif Wildheart", where = "Kharanos, Dun Morogh", path = { 6074, 6075, 6076 },
        steps = { { id = 6064, beast = "Large Crag Boar" }, { id = 6084, beast = "Snow Leopard" }, { id = 6085, beast = "Ice Claw Bear" } },
        training = { id = 6086, who = "Belia Thundergranite, Ironforge" }, src = { "S9", "S14" } },
    NightElf = { giver = "Dazalar", where = "Dolanaar, Teldrassil", path = { 6071, 6072, 6073 },
        steps = { { id = 6063, beast = "Webwood Lurker" }, { id = 6101, beast = "Nightsaber Stalker" }, { id = 6102, beast = "Strigid Screecher" } },
        training = { id = 6103, who = "Jocaste, Darnassus" }, src = { "S9", "S14" } },
    Orc = { giver = "Thotar", where = "Razor Hill, Durotar", path = { 6068, 6069, 6070 },
        steps = { { id = 6062, beast = "Dire Mottled Boar" }, { id = 6083, beast = "Surf Crawler" }, { id = 6082, beast = "Armored Scorpid" } },
        training = { id = 6081, who = "Ormak Grimshot, Orgrimmar" }, src = { "S9", "S14" } },
    Tauren = { giver = "Yaw Sharpmane", where = "Bloodhoof Village, Mulgore", path = { 6065, 6066, 6067 },
        steps = { { id = 6061, beast = "Adult Plainstrider" }, { id = 6087, beast = "Prairie Stalker" }, { id = 6088, beast = "Swoop" } },
        training = { id = 6089, who = "Holt Thunderhorn, Thunder Bluff" }, src = { "S9", "S14" } },
    Human = { giver = "Josephine Carson", where = "Goldshire, Elwynn Forest", unconfirmed = true,
        steps = { { beast = "Rockhide Boar" }, { beast = "Gray Forest Wolf" }, { beast = "Young Forest Bear" } },
        training = { who = "Isaac Chan, Goldshire" }, src = { "S14", "S20" } },
}
D.PetQuest.Troll = D.PetQuest.Orc -- same giver and chain (keyed by UnitRace's file name)

----------------------------------------------------------------------------
-- Consumables: known vendor items by kind and level (S7, S8). Amounts are
-- read from the tooltip at runtime, never stored. skill = First Aid needed.
----------------------------------------------------------------------------
D.Consumables = {
    drink = { [159] = 1, [1179] = 5, [1205] = 15, [1708] = 25, [1645] = 35, [8766] = 45 },
    food = {
        [4540] = 1, [4541] = 5, [4542] = 15, [4544] = 25, [4601] = 35, [8950] = 45,
        [117] = 1, [2287] = 5, [3770] = 15, [3771] = 25, [4599] = 35, [8952] = 45,
        [2070] = 1, [414] = 5, [422] = 15, [1707] = 25, [3927] = 35, [8932] = 45,
        [4536] = 1, [4537] = 5, [4538] = 15, [4539] = 25, [4602] = 35, [8953] = 45,
        [4604] = 1, [4605] = 5, [4606] = 15, [4607] = 25, [4608] = 35, [8948] = 45,
        [787] = 1, [4592] = 5, [4593] = 15, [4594] = 25, [21552] = 35, [8957] = 45,
    },
    bandage = { [1251] = 1, [2581] = 20, [3530] = 50, [3531] = 75, [6450] = 100, [6451] = 125, [8544] = 150, [8545] = 175, [14529] = 200, [14530] = 225 },
    health = { [118] = 1, [858] = 3, [929] = 12, [1710] = 21, [3928] = 35, [13446] = 45 },
    mana = { [2455] = 5, [3385] = 14, [3827] = 22, [6149] = 31, [13443] = 41, [13444] = 49 },
}
-- Never treat these as the kind their name suggests (Forever changed them).
D.ConsumableSkip = { [4596] = "Minor Discolored Healing Potion: on Forever it hurts you back for 75% of the heal" }
D.ConsumablesSrc = { "S7", "S8", "S2" }

----------------------------------------------------------------------------
-- Guides (plain language). Spec text from research/NOTES.md section 1.
----------------------------------------------------------------------------
D.Specs = {
    {
        key = "bm", name = "Beast Mastery", role = "Ranged damage, your pet does much of the work.",
        best = "Leveling. Every Forever leveling guide we read picks it.",
        how = {
            "Your pet holds the mob. You stand still and shoot.",
            "Keep Hunter's Mark and Serpent Sting up, use Arcane Shot and, from 20, Aimed Shot.",
            "From 25 the Summon Hawk talent sends hawks to help. Bestial Wrath (40) makes your pet much stronger for a short time.",
            "On trash that dies fast, skip stings and Arcane Shot to save mana.",
        },
        buttons = { "Hunter's Mark", "Serpent Sting", "Arcane Shot", "Aimed Shot", "Mend Pet" },
        talents = "Endurance Training, Focused Fire, Unleashed Fury, Ferocity, Summon Hawk, Intimidation, Frenzy, Bestial Wrath.",
        src = { "S12", "S15", "S16", "S18" },
    },
    {
        key = "mm", name = "Marksmanship", role = "Ranged damage from long range; the best area damage of the three.",
        best = "Groups and steady ranged damage. Uses a lot of mana.",
        how = {
            "Stand far back and shoot big shots: Aimed Shot, Arcane Shot, and Sniper Shot from the talent at 40.",
            "Hunter's Mark and Serpent Sting first, as always.",
            "Packs: Explosive Trap, Multi-Shot, Volley.",
            "Lone Wolf pays you for leaving the pet away, but since the 4 Dec changes most guides keep the pet.",
        },
        buttons = { "Hunter's Mark", "Serpent Sting", "Aimed Shot", "Arcane Shot", "Multi-Shot" },
        talents = "Lethal Attacks, Efficiency, Careful Aim, Trueshot Aura, Mortal Shots, Barrage, Sniper Shot.",
        src = { "S12", "S15", "S16" },
    },
    {
        key = "sv", name = "Survival", role = "Ranged and melee mixed. The hardest to play.",
        best = "Strong at 60, the weakest of the three while leveling.",
        how = {
            "Shoot first, then step in for Raptor Strike and Mongoose Bite while your shots are on cooldown, then step out again.",
            "Never stand 5 to 8 yards away: that is the dead zone where you can't shoot or hit.",
            "Traps work in combat on Forever: Immolation and Freezing Trap are part of the fight.",
            "Keep Hunter's Mark up: the Expose Prey talent can open Mongoose Bite from it.",
        },
        buttons = { "Hunter's Mark", "Aimed Shot", "Raptor Strike", "Mongoose Bite", "Wing Clip" },
        talents = "Entrapment, Savage Strikes, Surefooted, Deterrence, Predator's Edge, Expose Prey, Strider Kick, Lightning Reflexes.",
        src = { "S12", "S15", "S16", "S18" },
    },
}

-- Weapons by level (the same for every spec: your ranged weapon is most of your damage).
D.Weapons = {
    { when = "1 to 10", text = "Your starting gun or bow. Dwarves start with a gun. Buy Light Shot or Rough Arrow." },
    { when = "10", text = "Sharp Arrow or Heavy Shot unlock (more damage per shot). A Medium Quiver or Shot Pouch holds 10 stacks." },
    { when = "10 to 30", text = "Upgrade your bow, gun or crossbow before armor: it is most of your damage. Agility is your stat." },
    { when = "25", text = "Razor Arrow or Solid Shot." },
    { when = "30 to 40", text = "Leatherworkers make the Heavy Quiver (30) and Quickdraw Quiver (40)." },
    { when = "40", text = "Jagged Arrow or Accurate Slugs. Bows and crossbows shoot arrows; guns shoot bullets." },
    { when = "Melee", text = "A two-handed axe, sword, polearm or staff, or one-handed axes, swords, daggers and fist weapons. Survival uses it the most." },
}
D.WeaponsSrc = { "S7", "S15", "S21" }

D.PetGuide = {
    { title = "Get your pet at 10", text = "Your Hunter trainer gives Taming the Beast: tame three beasts with the Taming Rod, then learn Tame Beast, Feed Pet and Call Pet." },
    { title = "Taming", text = "Slow the beast with Concussive Shot first. Tame Beast is a long channel, the beast attacks you the whole time and your armor drops, so start at full health. You can't tame beasts above your level." },
    { title = "Happiness", text = "Happy, Content or Unhappy. An unhappy pet does less damage and can leave you. Feed it food it likes, near its own level. Dismissing it costs happiness." },
    { title = "Loyalty", text = "Six steps from Rebellious to Best Friend. It grows over time while your pet stays happy. Loyalty gives training points for pet skills." },
    { title = "Skills", text = "Bite, Claw, Dash and the rest come from taming a wild beast that knows the skill, using it, then teaching your own pet with Beast Training. Growl and resistances come from the pet trainer." },
    { title = "Good leveling pets", text = "A cat for damage. A bear, boar or carrion bird for safety; bears and boars eat almost anything. A wolf for groups." },
    { title = "In groups", text = "Turn Growl's autocast off in dungeons so your pet doesn't take the tank's mobs." },
}
D.PetGuideSrc = { "S13", "S14", "S20", "S30", "S31", "S5" }

D.TrapGuide = {
    { title = "Stings", text = "One sting per target: Serpent Sting for damage (4), Scorpid Sting to make it miss more (22), Viper Sting to drain mana (36)." },
    { title = "Traps on Forever", text = "Traps work in combat and share one 30 second cooldown. One fire trap and one frost trap can be out at once." },
    { title = "Which trap", text = "Immolation (16) burns one enemy. Freezing (20) holds one enemy; damage breaks it. Frost (28) slows a whole area. Explosive (34) hits every enemy near it." },
    { title = "Feign Death (30)", text = "Play dead to drop the fight. On Forever you die for real if you don't get up within six minutes." },
    { title = "Hunter's Mark", text = "Mark first: everyone's ranged attacks hit the target harder." },
    { title = "The dead zone", text = "Shots need 8 yards; melee works within 5. Between 5 and 8 yards you can do almost nothing: step back or step in." },
    { title = "Auto Shot", text = "Stand still: on Forever Auto Shot waits half a second after you stop moving. Shots and Raptor Strike don't reset it." },
}
D.TrapGuideSrc = { "S1", "S5", "S27", "S28" }

D.ClassQuests = {
    { level = 10, name = "Taming the Beast", text = "Your first pet (see the pet quest steps).", src = { "S9", "S14" } },
    { level = 35, name = "A Hunter's Quiver", text = "Neza Bloodsnout in the Riverglades, for the Matriarch Quiver.", unconfirmed = true, src = { "S14" } },
    { level = 50, name = "The Green Drake chain", text = "Ogtinc in Azshara, into the Sunken Temple: Hunting Spear, Devilsaur Eye or Devilsaur Tooth.", src = { "S14" } },
    { level = 60, name = "Rhok'delar", text = "The Molten Core bow chain. Molten Core isn't open on Forever yet.", src = { "S14" } },
}

----------------------------------------------------------------------------
-- What's new (newest first). Shown in Settings > What's new.
----------------------------------------------------------------------------
D.WhatsNew = {
    { version = "0.2.0", date = "2026-12-12", lines = {
        "Now the full Hunter companion, and every feature has its own switch in Settings > Features.",
        "Hunter bar: Aspect, Hunter's Mark, pet (call, revive, mend) and tracking buttons.",
        "Consumables bar: food, drink, bandage and potions, plus ammo and pet food cells.",
        "Dead zone warning and an optional Auto Shot bar, using Forever's own shot event.",
        "Reminders: no Aspect, a travel aspect in a fight, no tracking, your pet not out, the level 10 pet quest step.",
        "Trainer note at level up, and better ammo and quiver tips for your level.",
        "Learn the Hunter: the three specs, pets, aspects, stings and traps, weapons and ammo by level, class quests.",
        "If you used 0.1.0, everything you had stays as it was. The new bars and reminders start off: turn them on in Settings > Features.",
    } },
    { version = "0.1.0", date = "2026-12-06", lines = {
        "Ammo warnings, restock card, pet food helper and Feed Pet button, item protection, Needs attention panel.",
    } },
}
