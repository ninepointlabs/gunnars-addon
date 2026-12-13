# Gunnar's Addon v0.2.0: survey of other Hunter addons

Survey done 2026-12-12 (CT) for the v0.2.0 "full Hunter" work. Target client: WoW Forever 1.60.1, Interface 16001,
`WOW_PROJECT_ID` 18 (as `omaforge clients` reported for v0.1). Ideas only. No code was copied from any addon. Where we
read another addon's source, it was to see which game API it calls, not to reuse code.

Method:

- `omaforge search -c forever` for: hunter, pet, "auto shot", ammo, aspect, trap, swing (plus `--json` to get each
  addon's summary). CurseForge results are the ones omaforge marks as Forever-compatible. A few WoWInterface results are
  old Classic or retail addons that only matched by name.
- The CurseForge pages of about 15 addons (features, license field, last update) and the GitHub source of four
  (YaHT Classic, Quiver, FloAspectBar Forever, LibClassicSwingTimerAPI), read only to see which API they rely on.
- Blizzard's own UI code for Forever: `Gethe/wow-ui-source`, branch `forever`, commit `733304d` "1.60.1 (71346)"
  (2026-12-09), `version.txt` 1.60.1.71346. That is one build newer than the 71309 that v0.1 was checked against. Paths
  below are relative to `Interface/AddOns/`.
- Family notes: `forever-rogue/research/TRIM-PLAN.md` (section 2 "Other Rogue addons", section 1 "API limits") and
  `tazus-addon/research/NOTES.md`. Neither repo has an `ADDON-SURVEY.md`; this file follows the Rogue survey's layout.

Nothing here was tested in game. "Verify" marks what needs a test in the live client.

## 1. Forever results (omaforge)

All CurseForge results below say they are Forever-compatible. Downloads are total downloads, as omaforge shows them.
"Updated" is the date of the last file.

### Auto Shot and swing timers

| Addon | Source | Downloads | Updated | What it is |
|---|---|---|---|---|
| Hunter AutoShot Forever | curseforge:1718209 | 18k | 2026-11-13 | Standalone Auto Shot bar with a wind-up marker and range colours. GPLv3 [S10] |
| YaHT Forever | curseforge:1786545 | 5k | 2026-12-08 | Auto Shot bar tuned for kiting, deadzone and too-far warnings, Feign Death resist icon, aspect badge, pet alerts, ammo, tracking wheel. Public Domain [S11] |
| UPDOG's Forever Hunter Swing Timer & Tools | curseforge:1748660 | 13k | 2026-12-10 | Auto Shot, melee and off-hand timers for weaving, dead zone, wind-up and clip cues |
| Improved Auto Shot Timer | curseforge:1703965 | 6k | 2026-12-03 | Adds a "stop moving" bar on top of **Blizzard's own ranged swing timer**, plus a range indicator. ARR [S12] |
| Shot Window | curseforge:1725610 | 5k | 2026-10-17 | Red "stand still" zone on the game's own ranged swing timer, also for wands |
| HunterFlow | curseforge:1794598 | 2k | 2026-11-17 | Auto Shot bar with a move / stand-still "gold zone" |
| WeaponSwingTimer SixxFix | curseforge:398735 | 4.3M | 2026-11-15 | Classic swing timer fork with a Hunter Auto Shot bar; lists Forever, Classic, TBC, MoP. GPLv3 [S13] |
| Better Swing Timer, AppelSwingsForever, My Swing Timer, ForeverSwing | curseforge:1706093 / 1700867 / 1388925 / 1719950 | 73k / 116k / 87k / 2k | Oct to Dec 2026 | General melee and ranged swing bars |
| LibClassicSwingTimerAPI | curseforge:669849 | 118k | 2026-10-14 | Swing timer library with a Forever path built on `PLAYER_SWING`. GPL-3.0 [S14] |
| Cursor Shot Timer, Forever Quiver, Deadeye Forever, Hunter's Vigil, LaryIsland's SwingTimer | various | under 1k each | | Small Auto Shot bars |
| Hunter Shooting Sound, Better Gun Sounds | curseforge:1794689 / 1805812 | 2k / 3k | | Replace shot sounds (cosmetic) |

### Range and dead zone

| Addon | Source | Downloads | Updated | What it is |
|---|---|---|---|---|
| ForeverHunterDeadzone | curseforge:1708377 | 79k | 2026-12-12 | Lightweight range and dead zone helper |
| HunterRange | curseforge:1743183 | 13k | 2026-11-21 | Range bar: melee, dead zone, Auto Shot range, yards, sounds |
| Forever Range Tracker | curseforge:1752757 | 5k | 2026-12-10 | Optimal range, melee and dead zone, plus Auto Shot and swing timers |
| Simple Range Forever | curseforge:1786189 | 4k | 2026-12-10 | Range indicator for all classes |
| Forever Distance Hunter | curseforge:1717898 | 5k | 2026-12-07 | Approximate distance, adjusted for Hawk Eye talent |
| Good Range | curseforge:1740353 | 148k | 2026-12-08 | Target distance and range finder |

### Hunter all-in-ones

| Addon | Source | Downloads | Updated | What it is |
|---|---|---|---|---|
| HunterGod | curseforge:1796472 | 32k | 2026-12-12 | Range in yards, aspect reminder with click-to-cast, ammo and pet warnings, food bar, vendors and trainers on the map. GPLv3 or later [S15] |
| Hunter Forever | curseforge:1797102 | 24k | 2026-12-08 | Reminders, one-click Feed, bestiary, best ammo, Summon Hawk timers, threat. GPLv3 [S16] |
| Hamingway's HunterTools | curseforge:1800390 | 8k | 2026-11-28 | Swing timer, cooldowns, warnings, ammo, pet tools, map pins |
| HunterTools Forever | curseforge:1740323 | 8k | 2026-12-10 | Pet feeding, ability teachers, ammo upgrades, dungeon checks, weapon and scope comparisons |
| Nock | curseforge:1563115 | 16k | 2026-12-03 | Hunter HUD for Forever and TBC |
| FlashHUD | curseforge:1733508 | 6k | 2026-12-11 | Combat timers, cooldown tracking, pet tools, alerts |
| Hunter HUD (Forever) | curseforge:1760990 | 2k | 2026-12-09 | Spec HUD with shots, cooldowns, procs, aspect reminder |
| MHP-Hunter-Helper | curseforge:1718106 | 5k | 2026-12-06 | Rotation hints, cooldowns, Auto Shot timing |
| Deadeye | curseforge:1745019 | 2k | 2026-11-09 | Auto Shot bar, range strip, ammo with auto restock, aspect reminder, feed button |
| Ultimate Hunter, HunterStrip, HuntYou, Hunter's Vigil, Forever Hunter's Companion | various | 2k or less | | Smaller all-in-ones: pet mood and feeding, ammo, dead zone, aspect, Auto Shot bar |
| HunterSuite | curseforge:1447095 | 10k | 2026-11-14 | Hunter toolkit for TBC Anniversary and Forever |
| Sentinel Hunter Tools | curseforge:1448237 | 157k | 2026-12-11 | Pet monitoring, smart Misdirection (TBC), interrupt tracker, reminders |
| MaxDps Hunter | curseforge:98966 | 7.2M | 2026-12-04 | Rotation module for MaxDps (retail origin) |
| OneForAll - Forever | curseforge:1714201 | 6.4M | 2026-12-12 | General Forever all-in-one that includes Hunter pet data |

### Aspects, buffs, reminders

| Addon | Source | Downloads | Updated | What it is |
|---|---|---|---|---|
| FloAspectBar Forever | curseforge:1460576, github paradosi/FloAspectBar-Forever | 18k | 2026-12-01 | Aspect bar, one click per aspect. MPL 2.0 (from Floraline's original) [S17] |
| Hunter's Reminder | curseforge:1799809 | 3k | 2026-12-12 | Pulsing icon when Trueshot Aura or Aspect of the Hawk is missing; melee aspect prompt; tracking that follows your target. ARR (earlier versions MIT) [S18] |
| LauStance | curseforge:1454053 | 4k | 2026-11-30 | Stance, aura, form and aspect tracker that claims to work in combat. ARR [S19] |
| Aspect Reminder, Hunter Aspect Reminder, AspectBuddy, QuickAspects, Basic Aspect Bar | various | under 400 each | | Small aspect reminders and bars |
| Dyre's Buff Reminders | curseforge:1753804 | 92k | 2026-12-06 | Class buff reminders with one-click cast, ammo |
| BuffAlerts, ToppedOff Forever, Good to Go | curseforge:1706869 / 1718878 / 1782775 | 8k / 4k / 14k | Dec 2026 | Buff, consumable and ammo reminders |
| Cooldown Manager Ckraigs | curseforge:1413418 | 37k | 2026-11-12 | Skin for Blizzard's built-in Cooldown Manager |

### Traps

| Addon | Source | Downloads | Updated | What it is |
|---|---|---|---|---|
| Hunter Trap Timer | curseforge:1725592 | 1k | 2026-12-07 | 60 s armed-trap countdown from your own cast; tries to see the spring from new auras on enemies; no combat log. MIT [S20] |
| FloTotemBar-Forever (two uploads) | curseforge:1461030 / 1787236, github paradosi/FloTotemBar-Forever | 15k / 2k | Nov to Dec 2026 | Totem bar; the original FloTotemBar also offered a Hunter trap bar (not checked for Forever) |
| Crowd Control Timers | curseforge:1783059 | under 1k | 2026-11-28 | CC timers from own casts |
| Trapper, Ragnaros Trap Helper | wowinterface:10688 / 20409 | | 2010 / 2011 | Old retail trap addons; not Forever |
| Siphor's Shellfish Traps, others | | | | Not Hunter traps (matched the word only) |

### Ammo

| Addon | Source | Downloads | Updated | What it is |
|---|---|---|---|---|
| Hunter Ammo Forever | curseforge:1739055 | 17k | 2026-11-27 | Ammo bar, minimap button, Broker plugin, free quiver space, low-ammo sound, optional auto restock |
| AmmoWatch | curseforge:1721255 | 6k | 2026-12-11 | Ammo counter with pulses and voice alerts |
| QuiverSense | curseforge:1707717 | 2k | 2026-11-21 | Ammo bar, ammo targets, merchant restocking |
| AmmoSmart, Auto Reload Forever, MunicaoHunter, I'm out of Ammo! | various | 1k to 4k | | Counters and auto-buy |
| Free Bag Spaces | curseforge:340356 | 78k | 2026-11-18 | Free bag slots, plus ammo for Hunters |
| HandyNotes_ReagentVendors | curseforge:1767775 | 13k | 2026-12-01 | Ammo, reagent and poison vendors on the map |
| Magic Eraser | curseforge:1146812 | 67k | 2026-12-10 | Deletes and sells junk, including "outgrown" ammo (a reason for v0.1's protection) |

### Pet

| Addon | Source | Downloads | Updated | What it is |
|---|---|---|---|---|
| Lazy Feed Pet | curseforge:1454185 | 7k | 2026-12-09 | Happiness and loyalty, finds diet food in bags, feeds |
| Feed Me | curseforge:944618 | 58k | 2026-11-06 | Feed button that appears only when happiness is low; Feed Pet effect bar. ARR [S21] |
| PetSmart | curseforge:1725411 | 6k | 2026-12-10 | Pet care and reference |
| PetStatusAlert, Missing Pet (Class Pet Watcher) | curseforge:1500392 / 1414865 | 22k / 42k | Dec 2026 | Missing, dead or passive pet, wrong mode, low ammo |
| NetherPetXP, Pet XP Bar Plus, Experience Forever | curseforge:1707754 / 904963 / 1716340 | 11k / 90k / 14k | | Pet XP and loyalty bars |
| Tamed, TrueshotLodge, Blackthornes Pets, Forever Bestiary, Hunter Pet Atlas, TameDex, PetSkillScout, Beast Training Tracker, Forever Hunter Pets, HunterPetJournal, Hunter's Codex, Huntmaster | various | 14k to 379k | | Pet ability and taming guides (data, not play aids) |
| Hunter Hawk Forever | curseforge:1745244 | 4k | 2026-11-18 | Summon Hawk duration timers (new Forever spell) |
| PetTooltipInfo | curseforge:1631381 | 13k | 2026-12-04 | Pet ability tooltips plus swing and mp5 timers |

### Tracking

| Addon | Source | Downloads | Updated | What it is |
|---|---|---|---|---|
| AutoTrackers | curseforge:341035 | 48k | 2026-11-27 | Turns tracking back on when you forget; works with Hunter tracking |
| Forager | curseforge:1722103 | 20k | 2026-10-14 | Rotates Find Herbs, Find Minerals and Hunter tracking |
| Hunter's Reminder, YaHT Forever | see above | | | Tracking that follows the target; tracking wheel |

## 2. Classic Era, Classic and retail addons

| Addon | Link | Updated | Forever | What it does | API it relies on | License |
|---|---|---|---|---|---|---|
| YaHT (Classic) | github.com/Aviana/YaHT | 2021-06-19 | no (YaHT Forever is a separate upload) | Auto Shot timer with move / stand-still parts | `UNIT_SPELLCAST_SUCCEEDED` for spell 75, `START_AUTOREPEAT_SPELL` / `STOP_AUTOREPEAT_SPELL`, `UnitRangedDamage`, `UNIT_RANGEDDAMAGE`, combat log [S22] | Unlicense |
| Quiver (1.12.1, Turtle WoW) | github.com/SabineWren/Quiver | 2026-08-17 | no | Aspect tracker (icon only when not in Hawk; border while Pack), Auto Shot timer, cast bar, range indicator, Tranq Shot announcer, Trueshot Aura alarm, macro helpers (no-clip Steady Shot, FD-trap) | 1.12 API (`CastSpellByName`, old aura scans) [S23] | AGPL-3.0 |
| WeaponSwingTimer (LeftHandedGlove), SixxFix fork | curseforge:398735 | 2026-11-15 | SixxFix lists Forever | Melee and Auto Shot bars, retry bar after a failed shot, spell bar | Classic: combat log and spellcast events; Forever: not stated [S13] | GPLv3 |
| LibClassicSwingTimerAPI | github.com/Ralgathor/LibClassicSwingTimerAPI | 2026-10-21 | yes | Swing timer library for other addons | Classic: combat log; Forever: `PLAYER_SWING`, `UNIT_SPELLCAST_*`, `UNIT_COMBAT` for parries. Its `docs/FOREVER_API_FINDINGS.md` holds in-game probes on the Forever beta [S14] | GPL-3.0 |
| Fizzwidget Feed-O-Matic Classic | curseforge.com/wow/addons/fizzwidget-feed-o-matic-classic | n/v | no (marked abandoned) | Picks food the pet eats that you have no other use for, smaller stacks first; feed button and keybind | Classic pet and item API [S24] | n/v |
| Feed Me | curseforge:944618 | 2026-11-06 | yes | Feed button when unhappy; Feed Pet effect bar; custom allow and block lists | Pet happiness, bags; author says it cannot tell meat from fish [S21] | ARR |
| Zorlen (vanilla) | briankoponen.com/zorlen-addon-vanilla-world-warcraft | n/v | no | Function library for vanilla macros; not compatible with Classic | 1.12 API [S25] | n/v |
| Tamz_IsAttacking | gitea.com/D-C-M-Gaming/Tamz_IsAttacking | 2026-02-11 | no | `IsAutoShooting()`, `AutoShotOn()`, `AutoShotOff()` macro helpers | 1.12 API [S25] | n/v |
| Trapper, Ragnaros Trap Helper | wowinterface:10688 / 20409 | 2010 / 2011 | no | Trap timers and helpers | retail combat log era | n/v |
| JS' Hunter Bar | wowinterface:19009 | 2011 | no | Hunter-specific action bar (aspects, traps, tracking) | old action bar API | n/v |
| WeakAuras Hunter packs (Wago) | wago.io | n/v | not checked | Auto Shot, aspect, sting and trap auras | Most Classic packs read the combat log or enemy auras. EverAuras (a Forever WeakAuras fork) says custom code that compares secret values cannot work in combat [S26] | GPL-2.0 (WeakAuras) |

Not verified (no row): Hunter Shot Timer, ShotTimer, PetFeeder, Hunter Pet Happiness, HunterBar. Searches found Forever
uploads with similar purposes (above) but not these exact Classic projects.

## 3. What Forever's API allows (Blizzard's docs plus in-game reports)

### 3.1 What the docs say

Blizzard's generated API docs (`Blizzard_APIDocumentationGenerated/`) tag every call that can go secret. Meaning of the
flags, from `SecretPredicateAPIDocumentation.lua` and `RestrictedActionsConstantsDocumentation.lua`:

- `SecretWhen...Restricted`: the return or payload becomes a secret value while that restriction is on. Addon code can
  store a secret and pass it to some widgets, but it can't compare it, do arithmetic with it, or use it as a table key.
- `HasRestrictions`: the call or event is restricted for addons.
- `SecretArguments = "AllowedWhenTainted"`: addon code may pass secrets into it. `"AllowedWhenUntainted"`: only
  Blizzard code may.
- `NeverSecret = true` on a field: that field is always plain.
- Restriction types (`Enum.AddOnRestrictionType`): Combat ("the player is actively affecting combat"), Encounter,
  ChallengeMode, PvPMatch, Map, Chat. `C_RestrictedActions.IsAddOnRestrictionActive(type)` tells you which is on.
- `ADDON_RESTRICTION_STATE_CHANGED` "will always be fired before a restriction becomes active", with state
  `Activating` during the event (`RestrictedActionsDocumentation.lua` line 99). An addon can take a last snapshot then.
  Verify.
- `C_Secrets.Should...BeSecret` predicates let an addon ask in advance, for example
  `ShouldSpellAuraBeSecret(spellID)`, `ShouldSpellCooldownBeSecret(spellID)`, `ShouldUnitSpellCastBeSecret(unit, spellID)`,
  `ShouldUnitStatsBeSecret()`.

| API | File (line) | Flags | What it means for Gunnar |
|---|---|---|---|
| `COMBAT_LOG_EVENT_UNFILTERED` | `CombatLogDocumentation.lua` (132) | `HasRestrictions` | No combat log. LibClassicSwingTimerAPI found `RegisterEvent` returns false with no error, and `C_CombatLog.IsCombatLogRestricted()` is true everywhere, even out of combat in the open world [S14]. Tautellini's Forever notes say the same: do not build on the combat log [S29] |
| `PLAYER_SWING` (`swingDuration`, `swingType`) | `SwingTimerDocumentation.lua` (43) | **none** | Fires for each of the player's own swings; `swingType` 2 = Ranged (`Enum.PlayerSwingType`). This is what Blizzard's built-in swing timer (`Blizzard_SwingTimer/Blizzard_SwingTimer.lua`, loads only on Forever: `## AllowLoadGameType: camelot`) runs on |
| `C_SwingTimer.IsTargetWithinSwingRange(swingType)`, `EnableRangeCheck`, `PLAYER_SWING_RANGE_UPDATE` | `SwingTimerDocumentation.lua` (10 to 66) | none on returns | Range of your auto attack to the current target. Nil means "unknown", not "out of range" (doc text) |
| `UNIT_SPELLCAST_SUCCEEDED` | `UnitDocumentation.lua` (4847) | `SecretWhenUnitSpellCastRestricted`; `castBarID` is `NeverSecret` | Payload can go secret. Whether it does for "player" is per unit and spell (`ShouldUnitSpellCastBeSecret(unit, spellID)`) |
| `UNIT_SPELLCAST_SENT`, `_START`, `_FAILED_QUIET` | `UnitDocumentation.lua` (4805, 4819, 4730) | `SecretWhenUnitSpellCastRestricted` | Same as above |
| `START_AUTOREPEAT_SPELL`, `STOP_AUTOREPEAT_SPELL` | `SpellBookDocumentation.lua` (974, 980) | none, no payload | Auto Shot on and off. Blizzard's action buttons use them to flash Auto Shot (`Blizzard_ActionBar/Shared/ActionButton.lua` line 1026) |
| `C_Spell.IsAutoRepeatSpell`, `C_Spell.IsRangedAutoAttackSpell`, `C_Spell.IsCurrentSpell`, `C_ActionBar.IsAutoRepeatAction` | `SpellDocumentation.lua` (694, 821, 741), `ActionBarFrameDocumentation.lua` (688) | no secret returns | Readable |
| `UnitRangedDamage`, `UnitAttackSpeed`, `UnitRangedAttackPower` | `UnitDocumentation.lua` (2962, 682, 2944) | `SecretWhenUnitStatsRestricted` | Ranged speed is secret in combat; plain out of combat |
| `GetRangedHaste` (returns `quiverHaste` too) | `PlayerScriptDocumentation.lua` (935) | `SecretWhenUnitStatsRestricted` | Same |
| `C_UnitAuras.GetPlayerAuraBySpellID` | `UnitAuraDocumentation.lua` (397) | `SecretWhenUnitAuraRestricted`, `RequiresNonSecretAura` | In combat only auras Blizzard flags as non-secret come back |
| `C_UnitAuras.GetAuraDataByIndex`, `GetBuffDataByIndex`, `GetAuraDataBySpellName` | `UnitAuraDocumentation.lua` (208, 324, 245) | `SecretWhenUnitAuraRestricted`, index calls also `RequiresUnitAuraAccess` | Secret or error in combat |
| `UNIT_AURA` | `UnitAuraDocumentation.lua` (647) | `SecretWhenAurasRestricted` | Payload is fully secret while auras are secret |
| `UnitAura` / `UnitBuff` (old globals) | not in the generated docs | | Not documented on this branch; use `C_UnitAuras` |
| `C_Spell.GetSpellCooldown` | `SpellDocumentation.lua` (309); struct in `SpellSharedDocumentation.lua` (19) | `SecretWhenCooldownsRestricted`; `isEnabled` and `isActive` are `NeverSecret` | In combat you can still tell "on cooldown or not", not how long |
| `C_Spell.GetSpellCooldownDuration` | `SpellDocumentation.lua` (327) | returns a duration object, `AllowedWhenTainted` | Feed it to a Cooldown widget to show a secret cooldown without reading it |
| `C_Minimap.GetNumTrackingTypes`, `GetTrackingInfo(index)` (name, texture, active, type, subType, spellID) | `MinimapDocumentation.lua` (61, 103, struct 308) | none on returns | Tracking list and the active one are readable. Forever loads the mainline tracking menu (`Blizzard_Minimap/Mainline/Minimap.lua` line 896 calls `GetTrackingInfo`; `Blizzard_Minimap.toc` loads `[Family]\Minimap.lua` for all games) |
| `C_Minimap.SetTracking(index, on)` | `MinimapDocumentation.lua` (234) | `AllowedWhenUntainted` only (no protected flag) | Looks callable by addons. Hunter's Reminder switches tracking automatically out of combat [S18]. Verify in combat |
| `MINIMAP_UPDATE_TRACKING` | `MinimapDocumentation.lua` (274) | none | Event when tracking changes |
| `UnitCreatureType`, `UnitCreatureFamily` | `UnitDocumentation.lua` (1030, 996) | `SecretWhenUnitIdentityRestricted` | Target type for auto tracking; hidden in dungeons [S18] |
| `GetShapeshiftForm`, `GetShapeshiftFormInfo`, `GetNumShapeshiftForms` | not in the generated docs; used in `Blizzard_UIPanels_Game/Camelot/PaperDollFrameStats.lua` line 683 and `Blizzard_ActionBar/Shared/StanceBar.lua` | n/a | Exist. Hunter aspects on Forever are auras, not forms: FloAspectBar reads them as auras [S17]. So these don't help. Verify `GetNumShapeshiftForms()` is 0 on a Hunter |
| `C_Spell.IsSpellInRange` | `SpellDocumentation.lua` (948) | no secret returns | Range checks by spell (Auto Shot, a melee spell) for a dead zone display |
| `C_PetInfo.GetPetHappiness` | `PetInfoDocumentation.lua` (35) | none | As in v0.1 |

### 3.2 Auto Shot timing without the combat log

Answer: **yes, it works, and better than on Classic.** Details:

1. **Classic Era clients:** `UNIT_SPELLCAST_SUCCEEDED` does fire for the player's Auto Shot, spell 75, on each shot.
   YaHT Classic keys its timer on `spellID == 75` in that event, plus `START_AUTOREPEAT_SPELL` /
   `STOP_AUTOREPEAT_SPELL` and `UnitRangedDamage` [S22].
2. **Forever:** Blizzard added its own player swing system. `PLAYER_SWING` fires once per swing with the weapon speed as
   a plain number and `swingType` 2 for ranged. The docs put no secret flag on it. LibClassicSwingTimerAPI's author
   probed this on the Forever beta (build 70009, 2026-09-24/25) and reports [S14]:
   - Auto Shot fires `PLAYER_SWING` with type 2 and the ranged speed (2.091 on their bow).
   - The payload stayed plain mid-fight in a dungeon while `UnitAttackSpeed` was secret at the same moment.
   - `UNIT_SPELLCAST_SUCCEEDED` with spell 75 also fires for each shot, so an addon that listens to both gets two
     anchors per shot.
   - Moving cancels the shot with `UNIT_SPELLCAST_FAILED_QUIET` spell 75. The game retries about every 0.5 s and the
     shot lands about 0.5 s after the last cancel. YaHT Forever's page describes the same 0.5 s retry rhythm [S11].
   - Auto Shot fires no `UNIT_SPELLCAST_START` on Forever.
   - `START_AUTOREPEAT_SPELL` and `STOP_AUTOREPEAT_SPELL` both fire when Auto Shot is toggled.
   - `PLAYER_SWING` fires about 0.45 s before the attack resolves (measured for melee parries; the library treats it as
     a known skew).
   - `PLAYER_SWING_RANGE_UPDATE` fired only once, when range checking was enabled, then never again (a possible Blizzard
     bug).
   - The beta reported `WOW_PROJECT_ID` 1. v0.1 saw 18 on the live client. Detect Forever by Interface 16001, not by
     project id alone.
3. **Ranged speed:** readable out of combat (`UnitRangedDamage`, `UnitAttackSpeed` third return), secret in all combat,
   including open-world fights [S14 table 4.2]. In combat, take it from the `PLAYER_SWING` payload instead.
4. **Player cast events:** the "player" unit's `UNIT_SPELLCAST_SUCCEEDED` came back with plain Classic spell IDs in
   combat in a dungeon (Flash of Light, Judgement and others) [S14 section 4.3]. The same author later saw a **target's**
   `UNIT_SPELLCAST_START` spell ID go secret mid-fight. Player events are probably plain, but this is not proven for every
   event. Code must check `issecretvalue(spellID)` before using it as a key.
5. **Built-in timer:** Forever ships a Blizzard ranged swing timer (Edit Mode system "SwingTimer", account setting
   `ShowSwingTimer`, "Swing Timers" in Advanced options) [S12]. Improved Auto Shot Timer and Shot Window add overlays to it
   instead of drawing their own bar.

Verify in game for Gunnar: `PLAYER_SWING` type 2 per shot; whether Arcane Shot and Multi-Shot also fire it; the ammo
count drop per `PLAYER_SWING`; the 0.5 s retry after a move.

**Correction for `docs/API-CHECK.md`** (not edited, out of scope): its line "Auto Shot doesn't fire a per-shot cast event"
is out of date. `PLAYER_SWING` (type 2) and `UNIT_SPELLCAST_SUCCEEDED` (75) both fire per shot. That also gives v0.1's
ammo usage estimate a better input than "ammo before and after the fight". Recommend a follow-up fix to that doc.

### 3.3 Your own auras and cooldowns in combat

- **Auras: hidden in all combat.** Midnight 12.1 notes: while auras are secret (combat, encounters, M+, PvP) "all of
  the UnitAura APIs will now either return full secrets or nil when called by addons", except auras Blizzard flags as
  non-secret, and `UNIT_AURA` "now delivers a fully secret payload" [S27]. Forever authors see the same thing in the
  open world: Hunter Forever says "WoW Forever hides buffs from addons during a fight" and shows the aspect you last cast
  [S16]. FloAspectBar's changelog fixed "Auras cannot be accessed when secret" errors by freezing the highlight in combat
  [S17]. Rogue Arsenal (Rogue survey) can't read the Slice and Dice timer in combat. WhyHidden lists auras, cooldowns,
  casts, health and stats as hidden in restricted content [S28].
- **Cooldowns: hidden in combat.** `C_Secrets.ShouldCooldownsBeSecret()` was false out of combat and true in open-world
  combat on the beta. `isEnabled` and `isActive` stay plain [S14]. Blizzard's built-in Cooldown Manager shows them; an
  addon can pass `C_Spell.GetSpellCooldownDuration` to a Cooldown widget without reading it.
- **Out of combat:** auras, cooldowns and stats read normally. This matches the Rogue research.
- **Work-arounds that fit the rules:** take a snapshot at `ADDON_RESTRICTION_STATE_CHANGED` (state `Activating`), then
  follow your own cast events during the fight (an aspect stays on until you cast another, die or cancel it). Verify in
  game whether `C_Secrets.ShouldSpellAuraBeSecret(aspectID)` is false for any aspect or Trueshot Aura; if so, those
  stay readable in combat.

### 3.4 Tracking

`C_Minimap.GetTrackingInfo` and `MINIMAP_UPDATE_TRACKING` carry no secret flags, so the active tracking is always
readable. `C_Minimap.SetTracking` has no protected flag. Hunter's Reminder switches tracking to match the target out of
combat, and in dungeons switches once to the dungeon's main creature type, because "WoW Forever currently hides a mob's
type, name, and ID from add-ons inside dungeons" [S18]. Verify: does `SetTracking` work in combat, and does it trigger a
global cooldown (Classic tracking spells do)?

## 4. Can each idea work on Forever?

| Idea (seen in) | Works on Forever? | How, or why not |
|---|---|---|
| Auto Shot bar (YaHT, Quiver, Hunter AutoShot Forever) | **yes** | `PLAYER_SWING` type 2 + `START/STOP_AUTOREPEAT_SPELL` + `FAILED_QUIET` 75. Blizzard already ships a ranged swing timer |
| "Stop moving" window (Improved Auto Shot Timer, Shot Window, HunterFlow) | **yes** | 0.5 s before the next expected shot; the game's 0.5 s retry rule after moving |
| Clip warning for Aimed or Multi-Shot (UPDOG, Quiver no-clip macro) | partly | Own casts are visible; Quiver's macro helper idea needs `/run` logic that decides in combat, which is fine on own state but fragile. Verify cast events |
| Shots counted per fight for ammo | **yes** | Count `PLAYER_SWING` type 2 plus own shot casts; compare with the ammo slot after the fight |
| Range and dead zone (HunterRange, Deadzone, HunterGod) | **yes** | `C_Spell.IsSpellInRange` on Auto Shot and a melee spell, `C_SwingTimer.IsTargetWithinSwingRange`. Exact yards are not given (YaHT Forever, HunterGod say the same) |
| Aspect reminder out of combat (Hunter's Reminder, HunterGod) | **yes** | `C_UnitAuras.GetPlayerAuraBySpellID` out of combat |
| Aspect "wrong in combat" (Cheetah or Pack when a fight starts) | **yes, from cast history** | Snapshot before restriction, then own aspect casts. Hunter Forever and YaHT Forever do this |
| Click-to-cast aspect bar (FloAspectBar, HunterGod) | **yes** | Secure buttons set up out of combat; they keep working in combat |
| Trueshot Aura missing | yes out of combat; in combat from cast history | Same as aspects |
| Tracking menu or wheel (YaHT Forever) | **yes** | `C_Minimap` tracking API |
| Auto tracking by target type (Hunter's Reminder) | partly | Open world out of combat only; creature type is secret in dungeons |
| Remember tracking per zone, turn it back on (AutoTrackers, Forager) | **yes** | `MINIMAP_UPDATE_TRACKING`, `SetTracking` |
| Armed-trap countdown (Hunter Trap Timer) | partly | Own trap cast starts 60 s. Seeing the spring needs enemy auras, which are secret in combat; Hunter Trap Timer's method is a guess |
| Sting and Serpent Sting timers | partly, estimate only | Own cast + known duration; can't see resist, immune or early removal. Hunter Forever skips them for this reason [S16] |
| Feign Death resist alert (YaHT Forever) | unclear | No combat log; YaHT Forever infers it after "a little over a second" [S11]. Not worth building |
| Tranquilizing Shot announce (Quiver, YaHT Forever) | partly | Announce on cast only; miss can't be seen; addon Say/Yell only in instances [S11] |
| Cooldown display | already in the game | Blizzard Cooldown Manager; secret durations in combat |
| Threat, pet health sounds | no | Threat and other units' values are secret in combat |
| Feed button that shows only when hungry (Feed Me) | **yes, out of combat** | v0.1 already has the secure Feed button; it can't appear or change in combat (Hunter Forever says so) [S16] |
| Feed Pet effect bar (Feed Me) | out of combat only | Pet aura; secret in combat |
| Missing, dead or passive pet, Growl in groups (PetStatusAlert, Hunter Forever) | yes | `UNIT_PET`, `UnitIsDead("pet")`, pet action bar state. Verify pet action autocast reads |
| Ammo auto-buy without a click (Hunter Ammo Forever, Deadeye) | yes technically | Against v0.1's "only from your click" rule; skip |
| Vendor and trainer map pins (HunterGod, HandyNotes) | yes | Big data job; HandyNotes_ReagentVendors already does it |
| Bestiary, taming guides | yes | Data job; a dozen addons already do it |
| Rotation hints (MaxDps, MHP) | partly | Needs cooldowns and procs, which are secret in combat |
| WeakAuras packs | mostly no | Most need the combat log or enemy auras [S26] |

## 5. Ideas worth taking for Gunnar's Addon

Ranked by usefulness in play times feasibility on Forever. Gunnar is a low-level Dwarf Hunter (level 8 on Dec 6), so the
early-game wins come first.

1. **Aspect reminder with a cast button** (Hunter's Reminder, HunterGod, Hunter Forever, Quiver). Out of combat: warn
   when no aspect is on, or when Cheetah or Pack is on. Entering combat: snapshot the aspect at
   `ADDON_RESTRICTION_STATE_CHANGED`, then follow own aspect casts, and flag Cheetah or Pack as "wrong for this fight".
   One secure button that casts the right aspect. Fits the existing Needs-attention panel. Feasible now; verify the
   snapshot timing in game.
2. **Exact shots per fight for the ammo estimate** (new idea from the Forever API, nobody advertises it). Count
   `PLAYER_SWING` type 2 and own shot casts, and use that for "minutes of ammo left". Improves v0.1's best feature with no
   new UI. Verify that each shot fires exactly one `PLAYER_SWING` and that the ammo count drops by one.
3. **Auto Shot "stand still" cue on top of Blizzard's own timer** (Improved Auto Shot Timer, Shot Window, HunterFlow,
   YaHT Forever). Blizzard already draws the ranged bar, so Gunnar's should not draw a second one by default. Offer: a
   small move / stand-still marker driven by `PLAYER_SWING` type 2, `FAILED_QUIET` 75 and the 0.5 s retry rule, and a hint
   to turn on Blizzard's Swing Timers if it's off. **Decision for Tim:** overlay on Blizzard's bar (lighter, but tied to
   its frame) or a standalone bar (more work, works if Blizzard's is off). Assumed overlay plus an optional own bar.
4. **Range and dead zone strip** (ForeverHunterDeadzone, HunterRange, HunterGod). Melee / dead zone / Auto Shot / too far
   from `C_Spell.IsSpellInRange` and `C_SwingTimer.IsTargetWithinSwingRange`. High value while leveling (dead zone deaths).
   Band only, no exact yards.
5. **Pet status lines in Needs attention** (PetStatusAlert, Hunter Forever, Feed Me). Pet missing while you own one, pet
   on Passive, Growl on in a group or off when solo. Builds on v0.1's pet module. Verify pet action autocast reads.
6. **Tracking helper** (YaHT Forever wheel, AutoTrackers, Hunter's Reminder). Show the active tracking; one-click
   tracking menu; turn your chosen tracking back on after death or reload; optional out-of-combat switch by target type
   in the open world only. Useful from Track Beasts (early level) on. Verify `SetTracking` in combat and any GCD.
7. **Trueshot Aura reminder** (Quiver, Hunter's Reminder). Same engine as idea 1; only matters once the talent is taken.
8. **Armed-trap countdown from your own cast** (Hunter Trap Timer). 60 s icon per school, cleared on leaving combat. No
   spring detection. Low effort once cast tracking from idea 1 exists; traps come at level 16+.
9. **Summon Hawk timers** (Hunter Hawk Forever, Hunter Forever). New Forever spell; own cast plus a duration. Verify the
   spell id and duration first.

## 6. Ideas to skip and why

- **A full own Auto Shot bar as the main feature.** Blizzard ships one on Forever, and a dozen addons already do it. An
  optional bar at most (idea 3).
- **Sting, Serpent Sting and trap-spring timers that claim accuracy.** No combat log, enemy auras secret in combat; any
  bar would show guesses as facts. Hunter Forever skips them for the same reason.
- **Feign Death resist and Tranquilizing Shot miss detection.** Needs the combat log; only fragile timing guesses remain.
- **Threat meter, pet health sounds, rotation hints.** Threat, other units' health and cooldown lengths are secret in
  combat. Blizzard's Cooldown Manager and damage meter cover part of this.
- **Exact range in yards.** The game gives only fixed range bands; "exact" numbers are estimates.
- **Ammo or food auto-buy without a click.** Goes against v0.1's rule that the addon never buys without your click.
- **Vendor and trainer map pins.** Big data upkeep; HandyNotes_ReagentVendors and HunterGod already do it.
- **Bestiary, taming and pet ability guides.** About a dozen Forever addons already cover it; it's data, not supplies or
  play help.
- **Shot sound replacement.** Cosmetic; out of scope.
- **WeakAuras-style custom code.** Most Hunter packs need the combat log or enemy auras.
- **Using `GetShapeshiftForm` for aspects.** Aspects are auras on Forever, not forms (FloAspectBar reads auras).

## 7. Verify in game (first Hunter session)

1. `PLAYER_SWING` type 2 per Auto Shot, payload plain in combat; Arcane Shot / Multi-Shot behaviour; ammo drop per shot.
2. `UNIT_SPELLCAST_SUCCEEDED` for "player" with aspect spell ids in combat: plain or secret?
3. `ADDON_RESTRICTION_STATE_CHANGED` with state `Activating`: are player auras still readable during that event?
4. `C_Secrets.ShouldSpellAuraBeSecret` for each aspect and Trueshot Aura.
5. `GetNumShapeshiftForms()` on a Hunter (expect 0).
6. `C_Minimap.SetTracking` in and out of combat; does it trigger a GCD?
7. `C_Spell.IsSpellInRange` for Auto Shot (75) and Wing Clip or Raptor Strike in combat (plain?).
8. The 0.5 s retry after moving during Auto Shot.

## Sources (accessed 2026-12-12 unless noted)

- [S1] Gethe/wow-ui-source, branch forever, commit 733304d "1.60.1 (71346)": https://github.com/Gethe/wow-ui-source/tree/forever
  (files cited by path in section 3; read from a local shallow clone, accessed 2026-12-12)
- [S2] `omaforge search -c forever` for hunter, pet, "auto shot", ammo, aspect, trap, swing (run 2026-12-12)
- [S3] Gunnar's Addon `docs/API-CHECK.md` and `STATUS.md` (local, read 2026-12-12)
- [S4] forever-rogue `research/TRIM-PLAN.md` sections 1 and 2 (local, read 2026-12-12)
- [S5] tazus-addon `research/NOTES.md` (local, read 2026-12-12)
- [S10] Hunter AutoShot Forever: https://www.curseforge.com/wow/addons/hunter-autoshot-forever (accessed 2026-12-12)
- [S11] YaHT Forever: https://www.curseforge.com/wow/addons/yaht-forever (accessed 2026-12-12)
- [S12] Improved Auto Shot Timer: https://www.curseforge.com/wow/addons/improved-auto-shot-timer (accessed 2026-12-12)
- [S13] WeaponSwingTimer SixxFix: https://www.curseforge.com/wow/addons/weaponswingtimer-sixxfix (accessed 2026-12-12)
- [S14] LibClassicSwingTimerAPI, source and `docs/FOREVER_API_FINDINGS.md`, `CHANGELOG.md`:
  https://github.com/Ralgathor/LibClassicSwingTimerAPI and
  https://github.com/Ralgathor/LibClassicSwingTimerAPI/blob/main/docs/FOREVER_API_FINDINGS.md (accessed 2026-12-12;
  probes dated 2026-09-24 to 2026-10-04 on Forever beta builds 70009 and 70124)
- [S15] HunterGod: https://www.curseforge.com/wow/addons/huntergod (accessed 2026-12-12)
- [S16] Hunter Forever: https://www.curseforge.com/wow/addons/hunter-forever (accessed 2026-12-12)
- [S17] FloAspectBar Forever: https://www.curseforge.com/wow/addons/floaspectbar-forever and
  https://github.com/paradosi/FloAspectBar-Forever (`CHANGELOG.md`, `FloLib.lua`) (accessed 2026-12-12)
- [S18] Hunter's Reminder: https://www.curseforge.com/wow/addons/hunters-reminder (accessed 2026-12-12)
- [S19] LauStance: https://www.curseforge.com/wow/addons/laustance (accessed 2026-12-12)
- [S20] Hunter Trap Timer: https://www.curseforge.com/wow/addons/hunter-trap-timer (accessed 2026-12-12)
- [S21] Feed Me: https://www.curseforge.com/wow/addons/feed-me (accessed 2026-12-12)
- [S22] YaHT (Classic): https://github.com/Aviana/YaHT (`YaHT.lua`, LICENSE: Unlicense) (accessed 2026-12-12)
- [S23] Quiver: https://github.com/SabineWren/Quiver (README, LICENSE: AGPL-3.0) (accessed 2026-12-12)
- [S24] Fizzwidget Feed-O-Matic Classic: https://www.curseforge.com/wow/addons/fizzwidget-feed-o-matic-classic (search
  snippet only, accessed 2026-12-12)
- [S25] Zorlen reference: https://briankoponen.com/zorlen-addon-vanilla-world-warcraft and Tamz_IsAttacking:
  https://gitea.com/D-C-M-Gaming/Tamz_IsAttacking/src/ (search snippets only, accessed 2026-12-12)
- [S26] EverAuras: https://www.curseforge.com/wow/addons/everauras (search snippet only, accessed 2026-12-12)
- [S27] warcraft.wiki.gg, Patch 12.1.0 API changes notes: https://warcraft.wiki.gg/wiki/Patch_12.1.0/API_changes/notes
  (accessed 2026-12-12)
- [S28] WhyHidden: https://www.curseforge.com/wow/addons/whyhidden (accessed 2026-12-12)
- [S29] Tautellini, Forever addon development notes:
  https://github.com/Tautellini/TautelliniAddons/blob/main/docs/forever-addon-development.md (accessed 2026-12-12;
  checked by its author against build 70790)
