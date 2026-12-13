# Sources: Hunter research for Gunnar's Addon v0.2.0

All sources were read for this note on **2026-12-12** unless the line says "reused". Reused sources were opened by the
earlier My Azeroth Life Hunter guide research on 2026-12-05 (recorded in
`~/Projects/mal-guides-work/guide-research/hunter/SOURCES.md`) and their facts are taken from the guide pages built from
them (`~/Projects/mal-guides-work/pages/guides/hunter/*.md`); they were not re-opened on 2026-12-12. Claims that rest on a
reused source are only as current as 5 December 2026 (plus the guide's 9 December update).

Raw tooltip JSON fetched on 2026-12-12 is in the session scratchpad
(`/home/tim/.hermes/cache/scratch/claude-1000/s/474126800584/scratchpad/tt/`, not committed; it may be cleared).

## Blizzard (primary)

- **[S1]** WoW Forever Beta Development Notes thread (Kaivax), "Updated November 2". Entries of 24 Sep, 1, 8 and 16 Oct,
  26 Oct (racials) and the launch entry posted 3 Nov 2026, 3:20am (the "November 2" update: trap cooldown, Aimed Shot,
  Arcane Shot, Serpent Sting, Aspect of the Hawk, Barrage, Sniper Shot, Trueshot Aura, Lightning Reflexes, training cost).
  https://us.forums.blizzard.com/en/wow/t/wow-forever-beta-development-notes/2360696 (accessed 2026-12-12)
- **[S2]** WoW: Forever Hotfixes article, updated in place; newest entry 11 Dec 2026 (page dated 12 Dec). Hunter entries of
  9, 10, 11, 25 Nov and 4, 7, 8, 10 Dec. https://worldofwarcraft.blizzard.com/en-us/news/24315281/ (accessed 2026-12-12)
- **[S3]** Blizzard Hunter and Druid class deep dive (30 Sep 2026): talents from level 10, gold talents, Aimed Shot
  trained, pets scale from gear, no stun or interrupt without talents. https://worldofwarcraft.blizzard.com/news/24301515
  (reused, accessed 2026-12-05)
- **[S4]** Blizzard "Create the hero you want to be in World of Warcraft Forever" (race and class table).
  https://worldofwarcraft.blizzard.com/en-us/news/24304075/create-the-hero-you-want-to-be-in-world-of-warcraft-forever
  (reused, accessed 2026-12-05)

## Wowhead tooltip service (game data)

- **[S5]** Wowhead Forever spell tooltips, `https://nether.wowhead.com/tooltip/spell/<id>?dataEnv=16`. Read for spell IDs
  75, 2973, 1494, 13163, 1978, 3044, 1130, 5116, 13165, 19883, 883, 2641, 982, 1515, 6991, 5149, 136, 2974, 20736, 6197,
  1002, 1513, 13795, 1495, 2643, 19884, 5118, 781, 1499, 3043, 1462, 19885, 3045, 19880, 13809, 13161, 5384, 1543,
  19878, 13813, 3034, 13159, 19882, 1510, 20043, 19879, 19801, 19434, 34074, 1293241, 1310687, 1317257, 1299346, 19503,
  19577, 19574, 19263, 19306, 3674, 1221404. (accessed 2026-12-12)
- **[S6]** Wowhead Classic (Classic Era) spell tooltips, same IDs, `...?dataEnv=4`. (accessed 2026-12-12)
- **[S7]** Wowhead Forever item tooltips, `https://nether.wowhead.com/tooltip/item/<id>?dataEnv=16`, for every arrow,
  bullet, quiver, pouch, drink, food, bandage and potion ID listed in NOTES.md, plus 237041. (accessed 2026-12-12)
- **[S8]** Wowhead Classic item tooltips, same IDs, `...?dataEnv=4`. (accessed 2026-12-12)
- **[S9]** Wowhead quest tooltips (Forever dataEnv 16 and Classic dataEnv 4), quest IDs 6061 to 6089 and 6101 to 6103.
  `https://nether.wowhead.com/tooltip/quest/<id>?dataEnv=16` (accessed 2026-12-12)

## Community guides and databases (Forever)

- **[S10]** Method, WoW Forever all class spells, Hunter. https://www.method.gg/wow-forever/all-class-spells/hunter
  (accessed 2026-12-12)
- **[S11]** warcraft.wiki.gg, Hunter abilities (Forever), last edited 9 Dec 2026 06:31.
  https://warcraft.wiki.gg/wiki/Hunter_abilities_(Forever) (accessed 2026-12-12)
- **[S12]** Icy Veins WoW Forever talent calculator data, version 71309-de92effd (created 2026-12-05 05:22Z), stored in
  `~/Projects/mal-guides-work/data/talents/hunter.json` and cross-checked there against Blizzard's client tables (build
  1.60.1.71309, trait tree 1091). https://static.icy-veins.com/r2/icydb/wowf/talents/71309-de92effd/hunter.json
  (reused, accessed 2026-12-05)
- **[S13]** Conquest Capped, WoW Forever Hunter pets and pet abilities guides.
  https://conquestcapped.com/guides/wow-forever/wow-forever-hunter-pets/ and
  https://conquestcapped.com/guides/wow-forever/hunter-pet-abilities/ (reused, accessed 2026-12-05)
- **[S14]** Conquest Capped, Hunter class quests. https://conquestcapped.com/guides/wow-forever/hunter-class-quests/
  (reused, accessed 2026-12-05)
- **[S15]** Conquest Capped, Hunter overview, leveling and spec guides (Beast Mastery 1 Dec, Marksmanship 5 Dec, Survival
  1 Dec). https://conquestcapped.com/guides/wow-forever/wow-forever-hunter-overview/,
  https://conquestcapped.com/guides/wow-forever/wow-forever-hunter-leveling/,
  https://conquestcapped.com/guides/wow-forever/wow-forever-beast-mastery-hunter-guide/,
  https://conquestcapped.com/guides/wow-forever/wow-forever-marksmanship-hunter-guide/,
  https://conquestcapped.com/guides/wow-forever/wow-forever-survival-hunter-guide/ (reused, accessed 2026-12-05)
- **[S16]** Wowhead Forever Hunter rotation guides (Beast Mastery, Marksmanship, Survival, 4 to 5 Dec).
  https://www.wowhead.com/forever/guide/classes/hunter/beast-mastery/rotation-cooldowns-pve-dps,
  https://www.wowhead.com/forever/guide/classes/hunter/marksmanship/rotation-cooldowns-pve-dps,
  https://www.wowhead.com/forever/guide/classes/hunter/survival/rotation-cooldowns-pve-dps (reused, accessed 2026-12-05)
- **[S17]** Wowhead Forever Beast Mastery leveling tips (rank levels).
  https://www.wowhead.com/forever/guide/classes/hunter/beast-mastery/dps-leveling-tips (reused, accessed 2026-12-05)
- **[S18]** Icy Veins WoW Forever Beast Mastery, Marksmanship and Survival leveling guides.
  https://www.icy-veins.com/wow-forever/beast-mastery-hunter-leveling (and the marksmanship / survival equivalents)
  (reused, accessed 2026-12-05)
- **[S19]** Icy Veins WoW Forever Hunter class quests. https://www.icy-veins.com/wow-forever/hunter-class-quests
  (reused, accessed 2026-12-05)
- **[S20]** Timesaver.gg, WoW Forever Hunter pets. https://timesaver.gg/guides/wow-forever/hunter/pets
  (reused, accessed 2026-12-05)
- **[S21]** Warcraftmaps, where to buy arrows and bullets (Forever, build 1.60.1.71139).
  https://warcraftmaps.com/answers/where-to-buy-arrows-and-bullets (reused, accessed 2026-12-05)
- **[S22]** Warcraft Tavern, Forever Hunter leveling guide and class trainers list.
  https://www.warcrafttavern.com/forever/guides/hunter-leveling/ and
  https://www.warcrafttavern.com/forever/guides/class-trainers/ (reused, accessed 2026-12-05)
- **[S23]** Method, WoW Forever Hunter leveling guide and talents (28 Nov).
  https://www.method.gg/wow-forever/wow-forever-hunter-leveling-guide-and-talents (reused, accessed 2026-12-05)
- **[S24]** urgametips, WoW Forever Leatherworking quivers and ammo pouches.
  https://urgametips.com/wow-forever/professions/leatherworking/quivers-ammo-pouches/ (reused, accessed 2026-12-05)
- **[S25]** wowfdb, Hunter pets. https://wowfdb.com/classes/hunter/pets/ (reused, accessed 2026-12-05)
- **[S26]** Wowhead Forever Hunter pets guide (19 Nov). https://www.wowhead.com/forever/guide/35344
  (reused, accessed 2026-12-05)

## Classic Era and general references

- **[S27]** warcraft.wiki.gg, Dead zone (page notes the dead zone remains in Classic and Forever).
  https://warcraft.wiki.gg/wiki/Dead_zone (accessed 2026-12-12)
- **[S28]** warcraft.wiki.gg, Auto Shot. https://warcraft.wiki.gg/wiki/Auto_Shot (accessed 2026-12-12)
- **[S29]** warcraft.wiki.gg, Hunter (weapon types; page marked outdated, mostly modern).
  https://warcraft.wiki.gg/wiki/Hunter (accessed 2026-12-12)
- **[S30]** warcraft.wiki.gg, Loyalty (says loyalty remains in Classic and Forever). https://warcraft.wiki.gg/wiki/Loyalty
  (accessed 2026-12-12)
- **[S31]** warcraft.wiki.gg, Training point (formula level x (loyalty - 1)). https://warcraft.wiki.gg/wiki/Training_point
  (accessed 2026-12-12)

## Sibling research consulted for style and IDs (read only)

- `~/Projects/tazus-addon/research/sources.md` (drink item IDs checked on Wowhead Classic; Forever drink amounts differ).
- `~/Projects/forever-rogue/research/NOTES.md` (layout and caveat style).

## Not available or not used

- Wowhead Forever list pages (items/projectiles, quivers) returned 403 to curl on 2026-12-05 (reused note); the tooltip
  service was used instead.
- No Blizzard post found titled as a "talent rework" for Hunters on 2 November. The closest is [S1]'s "Updated November 2"
  entry (posted 3 Nov 3:20am), which is what NOTES.md treats as the Nov 2 rework.
