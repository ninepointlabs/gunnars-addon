# Hunter research notes (Gunnar's Addon v0.2.0)

Checked 2026-12-12 for WoW Forever, client 1.60.1, Interface 16001. Sources are numbered in `sources.md` and cited here
as [S1] etc. Plain language first, data tables after. "Forever" means World of Warcraft: Forever; "Classic" means Classic
Era (the 1.15 era realms that Wowhead calls "classic").

How to read the markers:

- **(unconfirmed, single source)**: only one source says it, and it has not been seen in game.
- **(reused)**: the fact comes from the 5 December My Azeroth Life research and was not re-opened today (see sources.md).
- Spell levels and IDs marked [S5]/[S6] come straight from Wowhead's Forever and Classic tooltip data, read today. That
  is game data, so it is the strongest evidence here short of logging in.

Big picture in five lines:

1. Forever keeps the Classic Hunter: ammo, quivers, pet happiness, loyalty, diets, training points, the dead zone.
2. The trainer levels are the Classic levels, with one big change: **Aimed Shot is a trainer spell at 20** [S5][S11].
3. **There is no Aspect of the Viper** on Forever's trainer lists [S10][S11][S15]. Mana is managed by talents and drinks.
4. Traps work in combat and share one 30 second cooldown [S1][S5]. Auto Shot needs you to stand still 0.5 s [S1].
5. Talents start at 10 (one point per level, 51 at 60) with new talents in all three trees [S3][S12].

---

## 1. The three specs after the talent rework

### What "the Nov 2 rework" is

Blizzard's development notes thread is titled "Updated November 2". Its launch entry (posted 3 Nov 2026, 3:20am) is the
last big pre-launch class pass [S1]. For Hunters it:

- gave **all traps one shared 30 second cooldown**;
- raised **Aimed Shot** bonus damage on all ranks by about 110%;
- raised **Arcane Shot** base damage about 30% (AP coefficient 0.1 to 0.15) and **Serpent Sting** base damage about 20%
  (AP per tick 3% to 5%);
- raised **Aspect of the Hawk** to 20, 35, 50, 70, 90, 110 ranged attack power for ranks 1 to 6;
- moved **Pathfinding** (Beast Mastery) from row 2 to row 3;
- raised **Barrage** to 5/10/15%, doubled **Sniper Shot** bonus damage, set **Trueshot Aura** to 20/35/50/75/100 ranged AP
  by rank, raised **Lightning Reflexes** to 3/6/9/12/15% Agility;
- set the total cost of all class training 1 to 60 at 206 to 207 gold, and stopped new spells auto-adding to action bars.

Later hotfixes changed numbers again [S2]: on 4 Dec Arcane Shot about 30% less damage, Hunter's Mark 90 RAP at max rank
(was 143), Trueshot Aura 90 at max rank (was 100), Lone Wolf 15% (was 20%), Volley 30 s cooldown, Summon Hawk about 25%
less, Strider Kick shares a cooldown with Aimed Shot and Multi-Shot. On 7 Dec some leftover early talents were removed
and refunded. On 8 Dec pets got 25% more base health and health scaling, 20% less auto attack damage, hit from the
Hunter's ranged hit, Mend Pet +25% healing, and the hawk cut was partly undone. On 10 Dec Explosive Trap and Frost Trap
fixes (Explosive Trap now hits consistently and triggers Entrapment).

### The talent data used here

The tree layout below is from `~/Projects/mal-guides-work/data/talents/hunter.json`, which is Icy Veins' calculator data
version 71309-de92effd (5 Dec 2026), cross-checked against Blizzard's client tables [S12]. It already includes the
Nov 2 changes and the 4 Dec values (Lone Wolf 15%). It does **not** include the 7 Dec removals or anything later; a later
build may differ. The data has 7 rows, 4 columns, and "gold" single-point talents at 10, 15, 20 and 30 points spent in the
tree (that is, the 11th, 16th, 21st and 31st point) [S3][S12].

Talent points: one per level from 10, so points = level - 9 [S3].

### Beast Mastery (the leveling spec)

**Role:** ranged damage with the pet doing much of the work. Every Forever leveling guide we have recommends leveling as
Beast Mastery (reused: Method, Icy Veins, Conquest Capped, Wowhead [S15][S17][S18][S23]).

**How it plays:** the pet tanks; you stand still and shoot. From 25 you can call two hawks.

Key talents [S12] (gold = one point, unlocks at that row):

| Points in tree | Talent | Plain meaning |
| --- | --- | --- |
| 0 | Deadly Aspects (5) | With Aspect of the Hawk, Auto Shot can proc 30% ranged attack speed for 12 s |
| 0 | Endurance Training (5) | Pet health and armor +15% |
| 5 | Focused Fire (2) | You and the pet do 2% more damage while the pet is out (new) |
| 10 | Bestial Swiftness (gold) | Pet moves 30% faster |
| 10 | Unleashed Fury (5) | Pet and hawks do 15% more damage |
| 15 | Summon Hawk (gold) | A hawk dive-bombs the target and fights for 18 s; up to 2 at once; shares Arcane Shot's cooldown (new) |
| 15 | Ferocity (5) | Pet and hawks +10% crit |
| 20 | Intimidation (gold) | Pet stuns the target 3 s; lots of threat (a taunt for the pet) |
| 20 | Bestial Discipline (2) | Pet Focus regen +20%; 50% of your mana regen continues while casting |
| 25 | Frenzy (5) | Pet crit gives 30% attack speed for 8 s |
| 30 | Bestial Wrath (gold) | Pet does 50% more damage for 18 s, 2 min cooldown |

Summon Hawk's tooltip says level 25 [S5], Intimidation 30, Bestial Wrath 40 [S5].

**What to press (single target), Wowhead's order [S16] (reused):** keep Hunter's Mark up, keep Serpent Sting up, Summon
Hawk, Arcane Shot every third time instead of a hawk, Aimed Shot when ready. Stand still for Auto Shot. Bestial Wrath with
Rapid Fire. Skip stings and Arcane Shot on trash that dies fast to save mana [S15].

### Marksmanship

**Role:** ranged damage from long range; best area damage of the three [S15] (reused).

**How it plays:** stand still and shoot big shots; pet optional (Lone Wolf).

| Points in tree | Talent | Plain meaning |
| --- | --- | --- |
| 0 | Hawk Eye (3) | +6 yards range |
| 0 | Lethal Attacks (5) | +5% crit |
| 5 | Improved Stings (3) | Serpent Sting +20% damage, Viper Sting cooldown -6 s, Scorpid Sting +45 s (new) |
| 5 | Efficiency (5) | Shots, stings, melee abilities cost 15% less mana |
| 5 | Careful Aim (5) | Attack power +100% of your Intellect (new version) |
| 10 | Rapid Killing (2) | Rapid Fire cooldown -2 min; a kill buffs your next shot |
| 10 | Lone Wolf (gold) | +15% damage with no active pet (new; was 20% before 4 Dec) |
| 15 | Trueshot Aura (gold) | Party and raid ranged AP aura, 45 yards |
| 15 | Mortal Shots (5) | Ranged crits +30% crit damage |
| 20 | Rapid Recuperation (2) | Serpent Sting lets mana regen continue while casting |
| 20 | Barrage (3) | Multi-Shot, Aimed Shot, Volley +15% |
| 20 | Scatter Shot (gold) | Short-range 4 s disorient |
| 25 | Ranged Weapon Specialization (5) | +5% ranged damage |
| 30 | Sniper Shot (gold) | 4 s cast, 45 yd shot, ranged damage + bonus; next 3 shots +10 yd range (new) |

Sniper Shot tooltip: level 40, 365 mana, 8 to 45 yd, 4 s cast, 15 s cooldown [S5].

**What to press, Wowhead [S16] (reused):** Hunter's Mark, Serpent Sting, Arcane Shot, Aimed Shot, Sniper Shot. Packs:
Explosive Trap, Multi-Shot, Volley. Since 4 Dec both Wowhead and Conquest Capped prefer keeping the pet over Lone Wolf
[S15][S16] (reused). Marksmanship is mana-hungry [S16].

### Survival (rebuilt)

**Role:** hybrid ranged and melee damage. Tops level 60 simulations in Conquest Capped's reading, hardest to play
[S15] (reused). Weakest of the three while leveling (Icy Veins [S18], reused).

**How it plays:** shoot, then step into melee for Raptor Strike and Mongoose Bite while shots are on cooldown, then step
out ("weaving"). Never stand 5 to 8 yards away (dead zone, section 6).

| Points in tree | Talent | Plain meaning |
| --- | --- | --- |
| 0 | Improved Tracking (5) | +5% damage to the creature type you are tracking |
| 0 | Deflection (5) | +5% parry |
| 5 | Entrapment (5) | Traps root targets 5 s |
| 5 | Savage Strikes (2) | Melee abilities +4% crit |
| 5 | Survivalist (5) | +10% health |
| 5 | Improved Wing Clip (3) | Wing Clip can root 5 s |
| 10 | Clever Traps (2) | Trap duration and trap damage +30% |
| 10 | Surefooted (3) | +3% hit, slows on you 30% shorter |
| 10 | Deterrence (gold) | +25% dodge and parry for 10 s |
| 15 | Survival Tactics (2) | Traps and Feign Death harder to resist |
| 15 | Predator's Edge (5) | Melee crits +30% damage, off-hand +50% (new) |
| 15 | Counterattack (gold) | Strike after a parry, roots 5 s |
| 20 | Resourcefulness (2) | Traps and melee abilities cost 60% less mana; crits keep mana regen going |
| 20 | Expose Prey (2) | Hits on a Hunter's Marked target can unlock Mongoose Bite (new) |
| 20 | Survivalist's Discipline (2) | Trap and Deterrence cooldown -40% (new) |
| 20 | Strider Kick (gold) | Kick for 100% weapon damage, +30% run speed 3 s; shares cooldown with Aimed Shot and Multi-Shot (new) |
| 25 | Lightning Reflexes (5) | +15% Agility |
| 30 | Lacerating Strikes (gold) | Mongoose Bite also bleeds for 40% of its damage over 21 s (new) |

**What to press, Wowhead's "chill weaving" [S16] (reused):** from range Aimed Shot, Serpent Sting if missing, Arcane Shot,
let Auto Shot fire; then run in for Raptor Strike plus Mongoose Bite (or Immolation Trap, Wing Clip); run out. Keep
Hunter's Mark up so Expose Prey can proc Mongoose Bite.

---

## 2. Weapons, ammo, quivers

### Weapons

- **Ranged:** bows, guns, crossbows [S29]. Bows and crossbows fire **arrows**; guns fire **bullets** (reused, [S21]). The
  ammo goes in the ammo slot and adds damage per second to the ranged weapon, so better ammo is a straight upgrade [S7].
- **Melee (Classic rules):** two-handed axes, swords, polearms and staves, and one-handed axes, swords, daggers and fist
  weapons; no maces; no shields [S29]. Dual Wield is trained at 20 and Parry at 8 on Forever [S11]
  (unconfirmed, single source).
- **Starting ranged weapon:** Dwarves and Tauren start with a gun, other Classic Hunter races with a bow [S29]. On
  Forever this was not checked separately.
- **Armor:** leather, and Forever's wiki lists **Mail at 40** from the trainer [S11] (unconfirmed, single source; the
  earlier research found no Forever source for this).
- **Stats:** Agility is the Hunter stat. Each point gives 2 ranged attack power, 1 melee attack power and 2 armor; about
  53 Agility per 1% crit at 60. Hit to 8% first for bosses (Wowhead, reused).
- Your ranged weapon is most of your damage while leveling; upgrade it before armor (Method, reused).
- Weapon skills (Bows, Guns, Crossbows and the melee types) are bought from weapon masters in the capitals (reused).

### Ammo by level (vendor tiers)

Verified on both Forever and Classic tooltips [S7][S8]; identical in both. Stack size 200. Note: the brief guessed Jagged
Arrow / Solid Shot at 25; the data says **Razor Arrow and Solid Shot at 25, Jagged Arrow and Accurate Slugs at 40**.

| Req. level | Arrow (item ID) | Bullet (item ID) | DPS added | Source |
| --- | --- | --- | --- | --- |
| 1 | Rough Arrow (2512) | Light Shot (2516) | 1.5 | General goods vendors |
| 10 | Sharp Arrow (2515) | Heavy Shot (2519) | 3.5 | Bow and gun merchants, most general goods |
| 25 | Razor Arrow (3030) | Solid Shot (3033) | 7.5 | Bow and gun merchants |
| 40 | Jagged Arrow (11285) | Accurate Slugs (11284) | 13 | Capital and some town vendors |
| 51 | Ice Threaded Arrow (19316) | Ice Threaded Bullet (19317) | 16.5 | Alterac Valley, Honored, bind on pickup |
| 52 | Thorium Headed Arrow (18042) | Thorium Shells (15997) | 17.5 | Engineering (shells); arrows by trading shells |

Vendor prices per 200 (Warcraftmaps [S21], reused): 10 copper, 50 copper, 3 silver, 10 silver for the four vendor tiers.

Crafted bullets (Engineering) [S7][S8]: Crafted Light Shot 8067 (lvl 5, 2 DPS), Crafted Heavy Shot 8068 (lvl 15, 4.5),
Crafted Solid Shot 8069 (lvl 30, 8.5), Hi-Impact Mithril Slugs 10512 (lvl 37, 12.5), Mithril Gyro-Shot 10513 (lvl 44,
15). Thorium Headed Arrows are traded for Thorium Shells (Warcraftmaps [S21], reused, unconfirmed, single source).
Swiftfeather Arrow and Swiftstrike Shot (best ammo, raid era) were made tradeable on 4 Dec [S2]; their item IDs and
source are not verified.

Drop-only ammo (Doomshot, Rockshard Pellets, etc.): sources disagree on whether it exists in Forever (reused). Do not ship.

### Quivers and ammo pouches

A quiver holds only arrows, an ammo pouch only bullets. Each takes a bag slot and gives ranged attack speed while it
holds ammo [S7]. All rows verified on Forever and Classic tooltips [S7][S8] (identical).

| Quiver (ID) | Pouch (ID) | Req. lvl | Slots | Haste | Where (reused) |
| --- | --- | --- | --- | --- | --- |
| Light Quiver (2101) | Small Ammo Pouch (2102) | 1 | 6 | 10% | Starting gear / vendor |
| Small Quiver (5439) | Small Shot Pouch (5441) | 1 | 8 | 10% | Bow and gun merchants |
| Light Leather Quiver (7278) | Small Leather Ammo Pouch (7279) | 1 | 8 | 10% | Leatherworking |
| Medium Quiver (11362) | Medium Shot Pouch (11363) | 10 | 10 | 10% | Bow and gun merchants |
| Hunting Quiver (3573) | Hunting Ammo Sack (3574) | 1 | 10 | 10% | Quest reward, bind on pickup |
| Quiver of the Night Watch (3605) | Bandolier of the Night Watch (3604) | 1 | 12 | 11% | Duskwood quest, bind on pickup |
| Heavy Quiver (7371) | Heavy Leather Ammo Pouch (7372) | 30 | 14 | 12% | Leatherworking 150 [S24] |
| Quickdraw Quiver (8217) | Thick Leather Ammo Pouch (8218) | 40 | 16 | 13% | Leatherworking 225 [S24] |
| Harpy Hide Quiver (19319) | Gnoll Skin Bandolier (19320) | 55 | 16 | 15% | Alterac Valley, Revered |
| Ancient Sinew Wrapped Lamina (18714) | none | 60 | 18 | 15% | Rhok'delar chain (Molten Core, not open) |

Not verified by ID: Ribbly's Quiver and Ribbly's Bandolier (the IDs I tried, 11882/11883, are other items), the new
Matriarch Quiver (lvl 35, 14 slots, 13%, quest "A Hunter's Quiver", Riverglades; reused, unconfirmed, single source) and
the Ban'ethil Quiver (reused, source unknown).

---

## 3. Pets

### Taming and the level 10 quest

- At 10 your Hunter trainer gives **Taming the Beast**. If you left your start zone, any Hunter trainer gives **The
  Hunter's Path**, which sends you back to the right trainer [S9][S14].
- You get a **Taming Rod**, tame beast 1, return; then beast 2; then beast 3. The last turn-in teaches Tame Beast, Feed Pet
  and Beast Training; then **Training the Beast** sends you to a pet trainer [S9][S14][S20] (reused for the reward list).
- Call Pet, Dismiss Pet and Revive Pet are also listed as learned from the quest at 10 [S11].

Quest chains with IDs (quest text read on Forever and Classic tooltips [S9]; identical):

| Race | Giver | The Hunter's Path IDs | Taming the Beast (beast, quest ID) | Training the Beast |
| --- | --- | --- | --- | --- |
| Dwarf | Grif Wildheart, Kharanos | 6074, 6075, 6076 | Large Crag Boar 6064; Snow Leopard 6084; Ice Claw Bear 6085 | 6086, Belia Thundergranite, Ironforge |
| Night Elf | Dazalar, Dolanaar | 6071, 6072, 6073 | Webwood Lurker 6063; Nightsaber Stalker 6101; Strigid Screecher 6102 | 6103, Jocaste, Darnassus |
| Orc, Troll | Thotar, Razor Hill | 6068, 6069, 6070 | Dire Mottled Boar 6062; Surf Crawler 6083; Armored Scorpid 6082 | 6081, Ormak Grimshot, Orgrimmar |
| Tauren | Yaw Sharpmane, Bloodhoof Village | 6065, 6066, 6067 | Adult Plainstrider 6061; Prairie Stalker 6087; Swoop 6088 | 6089, Holt Thunderhorn, Thunder Bluff |
| Human (new) | Josephine Carson, Goldshire | not found | Rockhide Boar, Gray Forest Wolf, Young Forest Bear | Isaac Chan, Goldshire |
| Skyborne (new) | Quel'ana Quickgale (or Elayaa Easewind), Valanaar | not found | Vuldren Alpha, Windsong Crawler, Ornery Galestrider | Quel'dora Quickgale |

Notes:

- The quest data settles the earlier Night Elf disagreement: the beasts are **Nightsaber Stalker** and **Strigid
  Screecher** [S9].
- The order of the three tames (boar, leopard, bear for Dwarves) is from Conquest Capped [S14] (reused); the quest IDs do
  not prove order. The three Hunter's Path IDs per race differ by which trainer sends you; which is which is not verified.
- Human and Skyborne rows are reused from [S14][S19][S20]; their quest IDs are not verified.
- Dwarf giver coordinates: Kharanos 45.8, 53.0; pet trainer Belia Thundergranite, Ironforge 70.8, 85.6; Kharanos pet
  trainer Peria Lamenur 46.6, 54.0 [S22] (reused).
- Each taming step is worth 840 XP [S14] (reused, unconfirmed, single source).

**Tame Beast (1515):** 60% of base mana, 30 yd, 20 s channel, your armor drops 100% while channeling; the beast attacks
you the whole time [S5]. Some guides say 10 s (reused); the Forever tooltip says 20. Since 24 Sep you cannot tame beasts
above your level [S1].

### Happiness, loyalty, diet

- **Happiness:** happy, content, unhappy. Damage 125% / 100% / 75% [S13] (reused). Feed Pet raises it; food near the
  pet's level works best [S5]. Dismiss Pet costs 50 happiness [S5].
- **Loyalty:** six levels, Rebellious, Unruly, Submissive, Dependable, Faithful, Best Friend. It rises with time and
  experience while the pet is kept happy; a neglected low-loyalty pet can leave you [S30]. The wiki notes loyalty is still
  in Classic and Forever [S30].
- **Training points:** level x (loyalty level - 1) [S31], so 300 at pet level 60 and Best Friend, matching Conquest
  Capped's 300 [S13] (reused).
- **Diet types:** meat, fish, cheese, bread, fungus, fruit (plus raw fish). Per family (Conquest Capped [S13], reused):
  bears and boars eat almost everything; cats, crocolisks, carrion birds: meat and fish; wolves, raptors, scorpids,
  spiders, birds of prey, foxes: meat; hyenas: meat, fruit; bats, gorillas: fungus, fruit; tallstriders: cheese, fungus,
  fruit; crabs: fish, bread, fungus, fruit; turtles: fish, fungus, fruit, raw fish; wind serpents: fish, cheese, bread.
  Gunnar's addon already reads the diet from the API, so this table is for display text only.

### Skills and training

- **Active abilities** (Bite, Claw, Dash, Dive, and each family's unique ability) are learned by taming a wild beast that
  knows the rank, using it, then teaching your pet through **Beast Training (5149)** [S20] (reused). Up to four active
  abilities on the bar [S13] (reused).
- **Passives** (Growl, Great Stamina, Natural Armor, resistances) are bought from the pet trainer [S13] (reused).
- Every family has one unique ability (Blizzard deep dive [S3], reused). The owl family is "Bird of Prey"; the fox is new.
- Turn **Growl** autocast off in dungeons [S13] (reused).
- Pets scale from your gear (crit, part of AP, armor, Stamina); player buffs no longer apply to pets [S3][S13] (reused).
- Stable: three pets in all (one out, two stabled) [S13][S25] (reused).

### Good leveling pets (reused [S13][S20][S26])

- **Fast cat** for damage (Claw and Bite to spend Focus). Swing speed matters most; pets range 1.0 to 2.7 s.
- **Bear, boar or carrion bird** for safety (multi-target threat, broad diet for bears and boars).
- **Wolf** (Furious Howl) for groups.
- For a Dwarf: no confirmed fast tame at 10 in Dun Morogh [S20] (reused); take any practice pet and swap later. Conquest
  Capped suggests the Starving Winter Wolf (knows Bite 2) [S14] (reused, unconfirmed, single source).

### Pet spells (all verified on [S5] Forever and [S6] Classic)

| Spell | ID | Level | What it does |
| --- | --- | --- | --- |
| Call Pet | 883 | 10 | Summons your pet |
| Dismiss Pet | 2641 | 10 | 5 s cast; sends the pet away; -50 happiness |
| Revive Pet | 982 | 10 | 10 s cast, 100% of base mana; pet returns with 15% health |
| Tame Beast | 1515 | 10 | 20 s channel to tame a beast |
| Feed Pet | 6991 | 10 | Feeds the selected food; raises happiness |
| Beast Training | 5149 | 10 | Opens pet training |
| Mend Pet | 136 | 12 | 5 s channel heal on the pet (Forever R1: 25/s; Classic 20/s; +25% since 8 Dec [S2]) |
| Eyes of the Beast | 1002 | 14 | Control the pet directly (Forever 2 min, Classic 1 min) |
| Beast Lore | 1462 | 24 | Shows a beast's damage, health, armor, diet |
| Scare Beast | 1513 | 14 | Fears a beast up to 10 s |

---

## 4. Aspects

Only one aspect at a time. Levels and IDs [S5][S6]:

| Aspect | ID | Level | What it does | When to use |
| --- | --- | --- | --- | --- |
| Aspect of the Monkey | 13163 | 4 | +8% dodge | Before 10, or when a mob is hitting you |
| Aspect of the Hawk | 13165 | 10 | + ranged attack power (R1 20; 110 at R6 [S1]) | Every fight from 10 |
| Aspect of the Cheetah | 5118 | 20 | +30% run speed; dazed 4 s if hit | Travel only |
| Aspect of the Beast | 13161 | 30 | Untrackable; Forever adds +50 melee AP (Classic: untrackable only) | Rare; Survival melee niche |
| Aspect of the Pack | 13159 | 40 | +30% speed for the group within 30 yd; dazes on hit | Group travel |
| Aspect of the Wild | 20043 | 46 | +45 Nature resistance for party/raid within 30 yd | Nature-damage fights |
| Aspect of the Viper | 34074 | n/a | **Not on Forever** | See section 8 |

Hawk rank levels: 10, 18, 28, 38, 48, 58 [S17] (reused).

---

## 5. Core abilities: level, ID, one line

Level = "Requires level" on the rank 1 tooltip. IDs are rank 1. Both read today on Forever [S5] and Classic [S6]; levels
agree on both except Aimed Shot (talent in Classic). Method [S10] and the Forever wiki [S11] list the same levels.

| Level | Spell | R1 ID | Plain explanation | Forever vs Classic tooltip |
| --- | --- | --- | --- | --- |
| 1 | Auto Shot | 75 | Keeps shooting the target, 8 to 35 yd | same |
| 1 | Raptor Strike | 2973 | Next melee swing hits harder | Forever: weapon damage + 5 |
| 1 | Track Beasts | 1494 | Beasts on the minimap | same |
| 4 | Serpent Sting | 1978 | Nature damage over 15 s | numbers differ |
| 4 | Aspect of the Monkey | 13163 | +8% dodge | same |
| 6 | Arcane Shot | 3044 | Instant Arcane damage, 6 s cd | Forever costs 11% of base mana |
| 6 | Hunter's Mark | 1130 | +ranged AP for all attackers on the target, shows it on minimap, 2 min | numbers differ |
| 8 | Concussive Shot | 5116 | 50% slow for 4 s, 12 s cd | same |
| 10 | Aspect of the Hawk | 13165 | +ranged attack power | same at R1 |
| 10 | Track Humanoids | 19883 | Humanoids on the minimap | same |
| 12 | Wing Clip | 2974 | Melee hit, 50% slow 10 s | same |
| 12 | Distracting Shot | 20736 | Pulls threat to you | same |
| 12 | Mend Pet | 136 | Heals the pet | numbers differ |
| 14 | Eagle Eye | 6197 | Zoomed far vision, 1 min | same |
| 14 | Scare Beast | 1513 | Fear a beast | same |
| 14 | Eyes of the Beast | 1002 | Control the pet | 2 min vs 1 min |
| 16 | Immolation Trap | 13795 | Fire trap, burns the first enemy over 15 s | Forever: 30 s shared cd, usable in combat |
| 16 | Mongoose Bite | 1495 | Strong counterattack after you dodge | Forever: weapon damage + 15; Expose Prey can unlock it |
| 18 | Multi-Shot | 2643 | Hits 3 targets | Forever: 6 s cd shared with Aimed Shot (Classic 10 s) |
| 18 | Track Undead | 19884 | Undead on the minimap | same |
| 20 | Aimed Shot | 19434 | Cast shot with bonus damage | **Forever: trained at 20, 2 s cast, shares cd with Multi-Shot**; Classic: talent, 3 s |
| 20 | Aspect of the Cheetah | 5118 | +30% run speed | same |
| 20 | Freezing Trap | 1499 | Freezes the first enemy up to 10 s; damage breaks it | Forever: 30 s shared cd, in combat |
| 20 | Disengage | 781 | Melee-range threat drop, 5 s cd | Forever: "disables auto-attack"; threat cut doubled [S1] |
| 22 | Scorpid Sting | 3043 | Debuff on the target | Forever: -2% hit 20 s; Classic: -Str/Agi |
| 24 | Beast Lore | 1462 | Inspect a beast | same |
| 24 | Track Hidden | 19885 | Stealth detection, hidden units on minimap | same |
| 26 | Rapid Fire | 3045 | +40% attack speed 15 s, 5 min cd | Forever adds melee speed |
| 26 | Track Elementals | 19880 | Elementals on the minimap | same |
| 28 | Frost Trap | 13809 | Ice patch, 60% slow 30 s | Forever: 30 s shared cd, in combat |
| 30 | Feign Death | 5384 | Play dead so enemies may drop you, 30 s cd | Forever: you die if not cancelled after 6 min |
| 30 | Aspect of the Beast | 13161 | Untrackable | Forever: +50 melee AP |
| 32 | Flare | 1543 | Reveals stealthed enemies in 10 yd for 30 s | same |
| 32 | Track Demons | 19878 | Demons on the minimap | same |
| 34 | Explosive Trap | 13813 | Fire damage to all within 10 yd plus burn | Forever: 30 s shared cd, in combat |
| 36 | Viper Sting | 3034 | Drains the target's mana over 8 s | Forever: 15 s cd |
| 40 | Aspect of the Pack | 13159 | Group run speed | same |
| 40 | Track Giants | 19882 | Giants on the minimap | same |
| 40 | Volley | 1510 | Channeled area damage, 6 s | Forever: 30 s cd, no minimum range (Classic 1 min) |
| 46 | Aspect of the Wild | 20043 | Nature resistance aura | same |
| 50 | Track Dragonkin | 19879 | Dragonkin on the minimap | same |
| 60 | Tranquilizing Shot | 19801 | Removes a Frenzy from an enemy | same |

Talent-granted spells (Forever IDs [S5]): Summon Hawk 1293241 (lvl 25), Trueshot Aura 1299346 (25), Deterrence 19263
(20), Counterattack 19306 (30), Intimidation 19577 (30), Scatter Shot 19503 (30), Strider Kick 1317257 (30), Bestial
Wrath 19574 (40), Sniper Shot 1310687 (40).

Trap rules on Forever: usable in combat; one Fire trap and one Frost trap can be out at once (16 Oct); all traps share one
30 s cooldown (Nov 2 notes) [S1][S5]. Classic tooltips say 15 s cooldown, out of combat only, one trap at a time [S6].

Other passives from the Forever wiki: Parry at 8, Dual Wield at 20, Mail at 40 [S11] (unconfirmed, single source).

Higher rank levels (reused from Wowhead's leveling guide [S17]): Raptor Strike 8, 16, 24, 32, 40, 48, 56; Serpent Sting
10, 18, 26, 34, 42, 50, 58; Arcane Shot 12, 20, 28, 36, 44, 52, 60; Hunter's Mark 22, 40, 58; Mend Pet 20, 28, 36, 44, 52,
60; Wing Clip 38, 60; Immolation Trap 26, 36, 46, 56; Mongoose Bite 30, 44, 58; Aimed Shot 28, 36, 44, 52, 60; Freezing
Trap 40, 60; Explosive Trap 44, 54; Volley 50, 58. Higher-rank spell IDs were **not** verified; resolve spells by name.

Possible Forever oddities, not confirmed:

- Method lists **Black Arrow** at 50 (spell 3674) [S10]. That spell exists in both the Classic and Forever tooltip data
  [S5][S6] (it is an old unused Classic spell), and the Forever wiki does not list it [S11]. Treat as not trainable
  (unconfirmed, single source).
- Method lists **Enchanted Flare** at 32 (spell 1221404, from Tome 237041) [S10]; Wowhead marks the tome "Added in Season
  of Discovery. May not be in WoW: Forever" [S7]. Do not ship.

---

## 6. The dead zone and Auto Shot

- **Dead zone:** melee works at 5 yards and closer, ranged attacks need 8 yards or more. Between 5 and 8 yards a Hunter
  can use almost nothing except the pet (and Scatter Shot, Volley) [S27]. The wiki page says the dead zone remains in
  Classic and Forever [S27]. Forever tooltips still show "8 - 35 yd range" for Auto Shot and shots [S5]. Conquest
  Capped's rule for Survival: never stand between 5 and 8 yards [S15] (reused).
- Forever Volley shows "35 yd range" with no minimum [S5]; Classic shows 8 to 35 [S6].
- **Auto Shot** fires once per ranged weapon swing (weapon speed, sped up by quiver haste, Rapid Fire etc.) [S28]. There
  is a 0.5 s delay before the first shot and after moving; moving stops Auto Shot [S28].
- **Forever:** "Auto Shot now requires you to stand still for 0.5 seconds before shooting, matching early versions of
  World of Warcraft." It still fires while you cast Aimed Shot or Sniper Shot (16 Oct dev notes) [S1]. A setting
  "Auto Attack/Auto Shot" switches between melee and ranged auto attack automatically [S1].
- Every Auto Shot and shot ability uses one piece of ammo (reused).
- Melee and ranged swing timers are separate, so a Raptor Strike between shots is free damage [S15] (reused).

---

## 7. Tracking

One tracking type at a time [S5]. All instant, no cost. IDs and levels [S5][S6]:

| Level | Tracking | ID |
| --- | --- | --- |
| 1 | Track Beasts | 1494 |
| 10 | Track Humanoids | 19883 |
| 18 | Track Undead | 19884 |
| 24 | Track Hidden | 19885 |
| 26 | Track Elementals | 19880 |
| 32 | Track Demons | 19878 |
| 40 | Track Giants | 19882 |
| 50 | Track Dragonkin | 19879 |

Survival's Improved Tracking adds 5% damage against the tracked type [S12], so tracking matters for damage on Forever.
Dwarves also have Find Treasure (racial).

---

## 8. Mana and Aspect of the Viper

- **No Aspect of the Viper on Forever.** It is absent from Method's Forever spell list [S10] and the Forever wiki's
  ability list [S11], and Conquest Capped says Forever has none [S15] (reused). The spell (34074) exists in Wowhead's
  tooltip data for both Forever and Classic [S5][S6], but Classic Era has no Viper either, so the tooltip only proves the
  ID is in the database, not that a trainer teaches it.
- Mana tools instead: Bestial Discipline, Efficiency, Rapid Recuperation, Resourcefulness, Careful Aim (Int to AP),
  drinking between fights, mana potions, and skipping stings and Arcane Shot on trash [S12][S15][S16].
- Arcane Shot and Summon Hawk cost 11% of base mana since 10 Nov [S2].
- Drinks restore more on Forever than on Classic (see section 11).

---

## 9. Class quests

| Level | Quest | Reward | Status |
| --- | --- | --- | --- |
| 10 | Taming the Beast (x3), Training the Beast | Tame Beast, Feed Pet, Beast Training, your pet | Verified IDs above [S9] |
| 35 | A Hunter's Quiver (Neza Bloodsnout, Riverglades, new) | Matriarch Quiver | (unconfirmed, single source) reused |
| 50 | The Green Drake chain (Ogtinc, Azshara; Sunken Temple) | Hunting Spear, Devilsaur Eye or Devilsaur Tooth (eye and tooth reworked) | [S14] reused |
| 58 to 60 | Beastmaster's set (Tier 0.5) chain | Armor set | reused, steps unverified |
| 60 | Rhok'delar chain (Ancient Petrified Leaf, Molten Core) | Rhok'delar bow, Ancient Sinew Wrapped Lamina | Molten Core is not among the raids opened 9 Dec (reused); not relevant yet |

Conquest Capped says there is no Hunter class quest between 10 and 50 and no trainer ability locked behind a quest [S14]
(reused).

---

## 10. Races and leveling

### Hunter races on Forever

Alliance: Human (new), Dwarf, Night Elf, High Order Skyborne. Horde: Orc, Tauren, Troll, Windshaper Skyborne. No Gnome
or Undead Hunters [S4] (reused).

Racials that matter (Blizzard's 26 Oct notes, reused via the guide's races page):

- **Dwarf:** Artisan's Precision, +1% hit (replaced Earth Fury). Stoneform. Find Treasure (also extra chest items).
  **The Classic Dwarf gun racial (Gun Specialization, +1% crit with guns) is not listed in any Forever source we found;**
  Blizzard said weapon specialization racials are not coming back, without naming guns. Do not show a gun bonus.
- Night Elf: Elune's Light (+10% crit 15 s, Method), Shadowmeld, Quickness.
- Orc: Command (+5% pet damage), Blood Fury, Hardiness.
- Troll: Berserking (15 s), Regeneration. The old Troll bow racial is likewise not in Forever sources.
- Tauren: Endurance, Plainsrunning, War Stomp.
- Human: Ruthless (+1% crit), Will to Survive.

### Leveling as a Dwarf (zones)

From the guide's leveling page (Conquest Capped 1 to 30, Warcraft Tavern after) [S15][S22] (reused):

| Levels | Alliance | Horde |
| --- | --- | --- |
| 1 to 10 | Dun Morogh (Coldridge Valley, then Kharanos), Elwynn, Teldrassil, Zephras Isle | Durotar, Mulgore, Zephras Isle |
| 10 to 20 | Loch Modan, Westfall, Darkshore | The Barrens, Silverpine Forest |
| 20 to 30 | Wetlands, Redridge, Duskwood, Ashenvale | Stonetalon, Ashenvale, Hillsbrad |
| 30 | Thousand Needles (25), Alterac Mountains, Arathi Highlands, Desolace, Stranglethorn Vale | same |
| 35 | Badlands, Dustwallow Marsh, Feralas, Riverglades (new), Swamp of Sorrows | same |
| 40 to 48 | Shen'dralas, Tanaris, Hinterlands, Searing Gorge, Azshara, Felwood, Blasted Lands, Un'Goro | same |
| 50 to 60 | Burning Steppes, Western/Eastern Plaguelands, Winterspring, Silithus, Deadwind Pass, Mount Hyjal | same |

Dwarf milestones: pet quest at 10 in Kharanos; Hall of Thanes (Ironforge, 13 to 20, new dungeon) gives a gun quest reward
(Calibrated Blunderbuss, reused); Loch Modan quest gives the Hunting Quiver/Ammo Sack (reused, unconfirmed, single
source); Duskwood gives the Night Watch quiver/bandolier (reused).

Before 10: kill from range, use Concussive Shot from 8, grind to 4 before questing [S15] (reused).

---

## 11. Consumables by level (with item IDs)

All IDs, names and required levels verified on Forever [S7] and Classic [S8] tooltips today. **Amounts differ:** Forever
food, drink, bandages and healing potions restore about 25% more than Classic (matches the 1 Dec hotfix [S2] for food,
bandages and healing potions; Forever drinks are also higher, e.g. Refreshing Spring Water 191 vs 151.2 mana). Never
hardcode amounts; rank by required level and read the tooltip.

### Water (stack 20)

| Req. lvl | Item | ID | Forever restores |
| --- | --- | --- | --- |
| 1 | Refreshing Spring Water | 159 | 191 mana / 18 s |
| 5 | Ice Cold Milk | 1179 | 546 / 21 s |
| 15 | Melon Juice | 1205 | 1046 / 24 s |
| 25 | Sweet Nectar | 1708 | 1679 / 27 s |
| 35 | Moonberry Juice | 1645 | 2394 / 30 s |
| 45 | Morning Glory Dew | 8766 | 3525 / 30 s |

### Vendor food (stack 20), by diet type

All six lines share the same levels (1, 5, 15, 25, 35, 45) and the same Forever amounts (73, 295, 665, 1054, 1673, 2585
health). The diet column is what pets eat [S13] (reused).

| Diet | Lvl 1 | Lvl 5 | Lvl 15 | Lvl 25 | Lvl 35 | Lvl 45 |
| --- | --- | --- | --- | --- | --- | --- |
| Bread | Tough Hunk of Bread 4540 | Freshly Baked Bread 4541 | Moist Cornbread 4542 | Mulgore Spice Bread 4544 | Soft Banana Bread 4601 | Homemade Cherry Pie 8950 |
| Meat | Tough Jerky 117 | Haunch of Meat 2287 | Mutton Chop 3770 | Wild Hog Shank 3771 | Cured Ham Steak 4599 | Roasted Quail 8952 |
| Cheese | Darnassian Bleu 2070 | Dalaran Sharp 414 | Dwarven Mild 422 | Stormwind Brie 1707 | Fine Aged Cheddar 3927 | Alterac Swiss 8932 |
| Fruit | Shiny Red Apple 4536 | Tel'Abim Banana 4537 | Snapvine Watermelon 4538 | Goldenbark Apple 4539 | Moon Harvest Pumpkin 4602 | Deep Fried Plantains 8953 |
| Fungus | Forest Mushroom Cap 4604 | Red-speckled Mushroom 4605 | Spongy Morel 4606 | Delicious Cave Mold 4607 | Raw Black Truffle 4608 | Dried King Bolete 8948 |
| Fish | Slitherskin Mackerel 787 | Longjaw Mud Snapper 4592 | Bristle Whisker Catfish 4593 | Rockscale Cod 4594 | Striped Yellowtail 21552 | Spinefin Halibut 8957 |

Forever change: several fish now give a "Well Fed" buff on Forever (Slitherskin Mackerel, Longjaw Mud Snapper, Bristle
Whisker Catfish, Rockscale Cod, Spinefin Halibut) and Forever's Longjaw Mud Snapper restores 665 health, more than its
level-5 tier [S7]. The addon's existing rule "keep Well Fed food for the player" will catch them.

### Bandages (First Aid skill required, stack 20)

| First Aid | Item | ID | Forever heals |
| --- | --- | --- | --- |
| 1 | Linen Bandage | 1251 | 84 / 6 s |
| 20 | Heavy Linen Bandage | 2581 | 144 / 6 s |
| 50 | Wool Bandage | 3530 | 203 / 7 s |
| 75 | Heavy Wool Bandage | 3531 | 378 / 7 s |
| 100 | Silk Bandage | 6450 | 504 / 8 s |
| 125 | Heavy Silk Bandage | 6451 | 800 / 8 s |
| 150 | Mageweave Bandage | 8544 | 1000 / 8 s |
| 175 | Heavy Mageweave Bandage | 8545 | 1384 / 8 s |
| 200 | Runecloth Bandage | 14529 | 1704 / 8 s |
| 225 | Heavy Runecloth Bandage | 14530 | 2504 / 8 s |

### Healing and mana potions (stack 5, 2 min cooldown)

| Req. lvl | Healing potion (ID) | Req. lvl | Mana potion (ID) |
| --- | --- | --- | --- |
| 1 | Minor Healing Potion (118) | 5 | Minor Mana Potion (2455) |
| 3 | Lesser Healing Potion (858) | 14 | Lesser Mana Potion (3385) |
| 12 | Healing Potion (929) | 22 | Mana Potion (3827) |
| 21 | Greater Healing Potion (1710) | 31 | Greater Mana Potion (6149) |
| 35 | Superior Healing Potion (3928) | 41 | Superior Mana Potion (13443) |
| 45 | Major Healing Potion (13446) | 49 | Major Mana Potion (13444) |

- The brief's "Minor 1/5": Minor Healing Potion has no level requirement (level 1); level 5 is the Minor Mana Potion.
- **Item 4596 differs:** Classic "Discolored Healing Potion" (lvl 5) is "Minor Discolored Healing Potion" on Forever, with a
  backlash effect (you suffer 75% of the heal over time) [S7][S8]. Do not rank it as a normal healing potion.
- Most potions come from Alchemy or the Auction House; which vendors sell potions on Forever was not checked.
- Mana potion amounts are the same on Forever and Classic [S7][S8].

---

## 12. What this means for the addon

v0.1 already covers ammo warnings, restock, pet food and protection. For v0.2.0 ("full hunter"), concrete suggestions:

### Data tables to ship (Lua, one file each, every row with a source tag)

1. **`Data/Spells.lua`: spells by level.** The 43 trainer rows in section 5 plus the 6 pet spells and talent spells:
   `{ level, name, r1SpellID, kind = "shot"|"sting"|"trap"|"aspect"|"track"|"pet"|"melee"|"utility", text }`. Use it for a
   "new at your level / visit the trainer" nudge. Resolve by **name** at runtime (`C_Spell.GetSpellInfo(name)` or the
   spellbook), not by rank IDs: only rank 1 IDs were verified, and ranks have other IDs. Leave out Aspect of the Viper,
   Black Arrow and Enchanted Flare.
2. **`Data/Ammo.lua`: ammo by level.** The six vendor tiers (arrow and bullet IDs, required level, DPS) plus the five
   Engineering bullets. Feed it to the restock card: "you can use Sharp Arrow (2515) now, your quiver holds Rough Arrow".
   Keep matching on item class/subclass as v0.1 does; the table adds the "better ammo is available" hint.
3. **`Data/Holders.lua`: quivers and pouches.** The 20 verified IDs with slots, haste and required level, so the upgrade
   check does not have to parse tooltips. Keep the tooltip fallback for unknown items (Matriarch, Ribbly's, Ban'ethil).
4. **`Data/PetQuest.lua`: pet quest steps per race.** Dwarf, Night Elf, Orc/Troll and Tauren chains with quest IDs
   (Hunter's Path, three Taming the Beast steps, Training the Beast), giver, zone and beast names. Use
   `C_QuestLog.IsQuestFlaggedCompleted(id)` to show "step 2 of 4: tame a Snow Leopard". Human and Skyborne rows by name
   only, flagged unverified, until someone records their quest IDs in game (a StoryTracker log from a Human Hunter would
   settle it).
5. **`Data/Consumables.lua`: food, water, bandages, potions.** IDs from section 11 with required level (or First Aid
   skill) and, for food, the diet type. This lets the pet food helper show "buy Haunch of Meat (2287) for a level 5 to 14
   meat eater" at a vendor, and gives a consumables bar its ranking. Amounts: read from tooltips, never stored.
6. **`Data/Aspects.lua`** (small): aspect name, level, and a one-line "when to use". Enables a reminder: "no aspect in
   combat" or "Cheetah on in combat (you will be dazed)". Aura reads may be restricted in combat on Forever (see
   docs/API-CHECK.md); check before building.
7. **`Data/Tracking.lua`** (small): the eight tracking spells. Optional reminder for Survival's Improved Tracking.

### Behaviour ideas, in order of value for a solo leveler

- **Trainer nudge:** at each even level, list the spells now trainable (from table 1) that the spellbook lacks.
- **Pet quest helper at 10:** the step tracker above, plus the Tame Beast tips (Concussive Shot first, 20 s channel, beast
  attacks you, armor drops to zero).
- **Ammo tier hint:** at level 10, 25, 40 and 51/52, say which ammo is now better and where it is sold.
- **Quiver ladder hint:** Medium at 10, Night Watch quest, Heavy (LW 150) at 30, Quickdraw (LW 225) at 40.
- **Dead zone teaching text** in help/tooltips only; the addon cannot measure exact range in combat reliably, so do not
  promise a live dead zone warning without checking `IsSpellInRange`/`CheckInteractDistance` behaviour on Forever first.
- **No Viper reminder logic.** Instead a "drink up" nudge when mana is low out of combat, reusing the consumables table.

### Things to verify in game before shipping

- Quest IDs for the Human and Skyborne taming chains; the order of the three tames.
- That Forever's trainer really offers no Aspect of the Viper and no Black Arrow (look at the trainer window at 20 and 50).
- Whether Parry (8), Dual Wield (20) and Mail (40) appear at the trainer.
- Ribbly's Quiver/Bandolier, Matriarch Quiver and Swiftfeather/Swiftstrike item IDs.
- Whether potions are sold by any vendor on Forever.
- Re-check [S2] for new Hunter hotfixes after 11 Dec before release; Forever changes weekly.

### Unconfirmed or single-source claims (summary)

- Mail at 40, Parry at 8, Dual Wield at 20 (Forever wiki only).
- Black Arrow at 50 and Enchanted Flare at 32 (Method only; evidence against both).
- Matriarch Quiver quest, Ban'ethil Quiver source, drop-only ammo, Thorium Headed Arrow trade (reused, single sources).
- 840 XP per taming step; Starving Winter Wolf with Bite 2 for Dwarves (Conquest Capped only).
- Happiness damage values 125/100/75 (Conquest Capped only on Forever).
- Tame Beast channel 20 s (tooltip) versus 10 s (two guides).
- Human and Skyborne taming quest givers and beasts (guides only, quest data not found).
