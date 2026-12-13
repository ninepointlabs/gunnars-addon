# STATUS: Gunnar's Addon (2026-12-12)

**What it is:** the WoW Forever-only Hunter companion for **Gunnar Hartmane** (Dwarf Hunter, Alliance). v0.1.0 covered ammo,
pet food and bag protection; v0.2.0 grows it into the full Hunter companion, with one switch per feature.

**Repo:** https://github.com/ninepointlabs/gunnars-addon (public), local `/home/tim/Projects/gunnars-addon`.

## v0.2.0 (PR #2, merged and released 2026-12-12)

- **PR #2** (`feature/v0.2.0-full-hunter` → `main`) merged 2026-12-12 at Tim's request with a merge commit, `d30919a`. CI passed.
- **Released v0.2.0** on 2026-12-12 at Tim's request (tag on `main` after this STATUS commit). Before tagging, `omaforge clients`
  reported Forever 1.60.1.71346 / Interface 16001, matching both TOCs. No Linux executables, so no autonomix-cli.
- **Still not done:** no in-game test, no install into the live AddOns folder.

Brief: Hermes for Tim, 2026-12-12, "grow it into the full Hunter companion".

### Research (in `research/`)

- `NOTES.md` + `sources.md` (S1 to S31): the three specs after the Nov 2 development notes, weapons and ammo tiers, quivers,
  pets and the level 10 quest per race, aspects, stings and traps, the dead zone, tracking, Viper, class quests, races,
  consumables with item ids. Spell, item and quest ids read from Wowhead's Forever and Classic tooltip data.
- `ADDON-SURVEY.md`: about 100 Forever Hunter addons from `omaforge search -c forever`, plus Classic and retail ones, with
  licences and what works on Forever's API. Ideas only; no code copied.

### Feature list (Settings › Features)

| Key | Label | Default new | Default from v0.1.0 | Secure |
|---|---|---|---|---|
| `ammo` | Ammo warnings | on | v0.1 `ammo.warn` | |
| `restock` | Restock card at merchants | on | v0.1 `merchant.nudge` | |
| `petCare` | Pet happiness and food warnings | on | v0.1 `pet.warn` | |
| `feedButton` | Feed Pet button | on | v0.1 `pet.feedButton` | yes |
| `consumables` | Consumables bar | on | off | yes |
| `hunterBar` | Hunter bar | on | off | yes |
| `deadZone` | Dead zone warning | on | off | |
| `autoShot` | Auto Shot bar | off | off | |
| `reminders` | Reminders | on | off | |
| `trainer` | Trainer note at level up | on | off | |
| `guides` | Learn the Hunter screen | on | on | |
| `protection` | Item protection | on | on | |
| `tooltips` | "Protected" line on item tooltips | on | v0.1 `tooltip.enabled` (account) | |
| `panel` | Needs attention panel | on | v0.1 `panel.enabled` | |
| `minimap` | Minimap button | on | v0.1 `minimap.hide` (account) | |

**Off means fully off:** `Core/Boot.lua` `EVENTS` maps every game event to the features that need it and `SyncEvents()`
registers an event only while one of them is on (only `PLAYER_REGEN_ENABLED` is core). Frames hide, the Auto Shot OnUpdate
is cleared, warnings, reminders and chat lines check their switch, the protection hooks return at once. Tests check every
switch on, off and on again.

### Decisions (and why)

1. **Existing users keep their behaviour.** `DB.Migrate` (schema 1 → 2) maps the five v0.1 toggles to switches, keeps every
   threshold, the usage history, locked items and positions, and starts the new frame and chat features off. Guides and the
   protection master switch are on (they show nothing new on screen). One chat line on the first login tells them where to
   turn the rest on.
2. **Auto Shot bar off for everyone by default.** Forever ships Blizzard's own ranged swing timer (survey 3.2); a second bar by
   default would be clutter. The survey suggested an overlay on Blizzard's bar; I built a small standalone bar instead,
   because Blizzard's frame name and layout can't be checked without the client. Tim to decide if an overlay is wanted.
3. **Dead zone as its own switch**, on for new characters: the survey ranked it high and it is the part Blizzard doesn't do.
4. **No sting, trap, cooldown or Feign Death timers.** Enemy auras are secret in combat and there's no combat log; they would be
   guesses (survey 6).
5. **No automatic tracking or aspect switching.** Everything is a button press. `C_Minimap.SetTracking` looks callable, but
   switching for you is the kind of automation the brief rules out.
6. **No Aspect of the Viper, Black Arrow or Enchanted Flare** (not on Forever's trainer; research 5 and 8). `tools/check-data.lua`
   fails if one is added.
7. **No Dwarf gun bonus shown** (no Forever source lists it).
8. **Restock card now picks the best ammo tier you can use**, then your current ammo, then the cheapest (v0.1 picked the cheapest).
   Ammo above your level is left out. This is a behaviour change inside an existing feature; it's what a Hunter wants.
9. **Ammo estimate unchanged** (before and after each fight). `PLAYER_SWING` could count shots exactly, but that's unverified.
10. **Consumables share the pet food logic:** the bag scan and the "Well Fed" check come from `Modules/Pet.lua`; the ammo and pet
    food cells call `Ammo.State` and `Pet.FeedMacro`. Amounts are read from tooltips because Forever changed them.
11. **Guides kept in the addon** (Tazu kept them; Rogue and Parzelle moved them to a website). The brief asked for them, and
    there is no Gunnar website.
12. **"What's new"** lives in Settings › What's new (Data/Hunter.lua `WhatsNew`), not a separate screen.
13. Repo description and the TOC Title/Notes now say "the full Hunter companion".

### Conflicts between sources and the brief

- The brief's "Nov 2 talent rework": no Blizzard post has that name. The closest is the dev notes thread "Updated November 2"
  (posted 3 Nov). The talent text uses Icy Veins' 5 Dec calculator data, which includes those notes and the 4 Dec values but
  not the 7 Dec talent removals.
- The brief listed Jagged Arrow / Solid Shot at 25: the data says Razor Arrow / Solid Shot at 25, Jagged Arrow / Accurate
  Slugs at 40.
- The brief's "Aspect of the Viper if present": not present.
- Tame Beast: 20 s channel per the Forever tooltip, 10 s per two guides (the addon says "a long channel").
- Survey vs research: the research said not to promise a live dead zone warning before checking `IsSpellInRange` and
  `CheckInteractDistance`; both are in Forever's API docs with no secret returns, so it's built, and shows nothing when an
  answer is unreadable.

### Gaps

- Human and Skyborne pet quest ids not found: Human steps are by name and marked unconfirmed; Skyborne isn't in the data.
- Only rank 1 spell ids are verified; spells are looked up by name.
- Your aspect in combat is the last known one (auras are secret in combat).
- `CheckInteractDistance` may be restricted in combat on Forever; then the dead zone line never shows "Dead zone".
- No key bindings for the new bars (same as v0.1's Feed button).
- Matriarch Quiver, Ribbly's Quiver and Swiftfeather/Swiftstrike ammo ids are not verified, so not in the data.

### Checks run (2026-12-12)

- `lua5.1 tests/run.lua`: **49 passed, 0 failed**; the same under `luajit`.
- `lua5.1 tools/check-data.lua`: OK (48 spells, 4 ammo tiers, 19 quivers and pouches, 6 pet quest chains, 3 specs), and no em
  dash, en dash or emoji in any shipped file.
- Every `.lua` file passes a syntax check. CI runs syntax, tests and the data check.
- New tests: every switch on/off/on (events, frames, warnings), everything off (only core events, no frames, no OnUpdate, no
  chat, every screen renders), login with everything on and everything off, v0.1.0 data migration (all settings and data,
  idempotent), a fresh character's defaults, consumables and pet food picked from mocked bags (level, buff food, First Aid
  skill, Forever's backlash potion), both bars' macros and combat freeze, reminders and the pet quest steps, the trainer
  note, Auto Shot and dead zone, secret values everywhere.
- APIs used for v0.2.0 were checked against Forever's generated API docs, build 1.60.1.71346 (docs/API-CHECK.md).
- **Not run:** anything in game. Nothing installed into the live AddOns folder.

### In-game checklist for Tim (v0.2.0)

1. `tools/install-dev.sh`, `/reload`, `/gunnar`. As a v0.1.0 user you should see one chat line about version 0.2.0, and the
   same panel and Feed button as before. Settings › Features shows the new switches off.
2. Turn on the Hunter bar and consumables bar. Check each cell's tooltip and that one press does one thing: Aspect (left
   Hawk or Monkey, right Cheetah), Hunter's Mark on an enemy, the pet button (call, then mend; after the pet dies, revive).
3. `/gunnar debug` with Auto Shot running (turn on the Auto Shot bar): `swingEvent=true` and a speed. Move during Auto Shot:
   the bar should say "Moving: shot waits".
4. Stand about 6 yards from a mob, in and out of combat: the dead zone line should read "Dead zone: step back".
5. Put on Aspect of the Cheetah and pull: one chat line warns you. Out of combat with no aspect: "No Aspect on" in the panel.
6. At level 10 (or on an alt): the pet quest step shows in Needs attention and Learn › Class quests.
7. Level up: one chat line with the new trainer spells (or none if you already know them).
8. Check `C_Spell.GetSpellInfo("Aspect of the Hawk")` returns nothing on a character below 10 (spell detection).
9. Learn the Hunter screens read well; Pet screen shows loyalty and training points.

## v0.1.0 history (2026-12-06)

**What it is:** the WoW Forever-only supplies companion for **Gunnar Hartmane** (Dwarf Hunter, Alliance, level 8 on Dec 6). It covers ammo, pet food and bag protection. Built from `~/Projects/designer-briefs/gunnars-addon.md`, modeled on Tazu's Addon (same structure, TOC conventions, widget kit, README, packaging and an About screen).

**Repo:** https://github.com/ninepointlabs/gunnars-addon (**public**), local `/home/tim/Projects/gunnars-addon`. Commits use `Nine Point Labs <179739321+ninepointlabs@users.noreply.github.com>`.
- **Public + topics** `wow-addon`, `world-of-warcraft` on 2026-12-06 at Tim's request; `omaforge search -c forever gunnar` finds `github:ninepointlabs/gunnars-addon`.
- **PR #1** (`feature/v0.1` → `main`) **merged 2026-12-06 at Tim's request** with a merge commit, `2faf198`. CI passed on the PR.
- **Released v0.1.0** on 2026-12-06 at Tim's request (tag on `main` after this STATUS commit). Before tagging, `omaforge clients` reported Forever 1.60.1.71309 / Interface 16001, matching both TOCs. No Linux executables, so no autonomix-cli.
- **Still not done:** no in-game test, no install into the live AddOns folder, no posts.

## Step 0: API check

See `docs/API-CHECK.md`. It was checked against Blizzard's own UI code for the installed client: wow-ui-source `forever` branch at 1.60.1 (71309), the build `omaforge clients` reports (Interface 16001). Nothing was tested in game.
- **Readable:** the ammo slot (`GetInventoryItemCount("player", 0)`), the ranged weapon type, quivers and pouches and their slots, bag items, the merchant list (`C_MerchantFrame.GetItemInfo`), buy (`BuyMerchantItem`), the buyback list, pet happiness and loyalty trend (`C_PetInfo.GetPetHappiness`), the diet, and `C_PetInfo.CanPetEatItem`.
- **Gaps:**
  - There is no per-shot data (no combat log), so usage is learned per fight.
  - Happiness has only 3 steps.
  - Selling and deleting can't be blocked, so the addon offers Buy back after a sale and asks before a delete.
  - Third-party junk sellers and sorters only honour protection if they call the addon's public check.
  - Quiver haste and ranged speed are secret while unit stats are restricted.
  - Projectile subclass ids are undocumented.
  - The rule for how food level affects pet happiness is undocumented.
  - The bank is only readable while it's open.

## v0.1 (PR #1, released as v0.1.0)

1. **Ammo warnings:**
   - Low and "almost out" warnings by shots (400 and 100 by default) and by estimated combat minutes (10 by default), all configurable.
   - The minutes estimate is learned from the ammo count before and after each fight (last 30 fights, after 60 s of logged combat).
   - Wrong-ammo warning (bow or crossbow = arrows, gun = bullets).
   - Warnings for no ammo equipped while you carry some, and for a wrong-kind quiver or pouch.
2. **Restock nudge:**
   - A card next to the merchant window lists the matching ammo and pet food the vendor sells, with a suggested amount: fill the quiver or pouch (slots × stack), or 4 stacks without one; pet food up to 20.
   - Optional Buy buttons are **off by default**. Purchases are split by the merchant's max stack and refused if you can't afford them.
3. **Pet food helper:**
   - Warns at Content and alerts at Unhappy, when loyalty is falling, and when the pet is dead.
   - Lists the food in your bags your pet eats, in feed order: food you can't eat, then plain food (cheapest, smallest stack first), with buff food kept for you. Raw meat is kept too if you turn that on.
   - Low and no food warnings.
   - The Feed Pet secure button (`/cast Feed Pet` + `/use bag slot`, out of combat) is shown only with a pet and food.
4. **Item protection:**
   - Covers ammo, quivers and pouches, pet food (while the pet is out), and items you lock with `/gunnar protect`.
   - A tooltip line marks protected items.
   - The delete guard closes Blizzard's dialog and asks; "Allow" lets one delete through within 60 s.
   - The sell guard offers Buy back when a protected item shows up in the buyback list.
   - Public `GunnarsAddon_IsProtected(bag, slot)` and `GunnarsAddon_IsItemProtected(itemID)` for other addons.
   - Opt-in: Blizzard's "Ignore this bag" on the quiver's bag for Clean Up.
5. **Needs attention:** a small movable on-screen panel, plus the same list on Home. It covers low or out of ammo, wrong ammo, wrong holder, no holder (a tip), a quiver or pouch upgrade in your bags (slot count read from its tooltip), low or no food, Content or Unhappy, loyalty, and a dead pet. Its count shows on the minimap badge and the Home nav badge.

**Window:** Home · Supplies (Ammo, Pet) · Bags (Protection) · Settings (General, Warnings, Merchant, About). About names Gunnar and links the sister addons. Slash commands: `/gunnar` or `/hunter`.

## Checks run

- `lua5.1 tests/run.lua`: **28 passed, 0 failed**. The same under `luajit`.
- The test file covers:
  - TOC parity, Interface 16001, and no leftover Tazu or Shaman code.
  - Ammo states, thresholds, mismatch, holders, usage learning and skipped fights, and secret ammo counts.
  - Pet states, food order and the Feed button's macro and combat freeze.
  - The merchant scan, suggestions, bundles, split buying and the affordability check.
  - The protection reasons, the delete guard, the sell guard and Buy back, the Clean Up flag and the tooltip line.
  - The panel, chat announcements, every screen and settings tab rendering, slash commands, and the non-Forever refusal.
- Every `.lua` file passes a syntax check.
- CI (`.github/workflows/test.yml`) runs the syntax check and the tests on the PR.
- **Not run:** in-game testing. Nothing was installed into the live AddOns folder, as instructed.

## In-game checklist (for Tim's review)

1. `tools/install-dev.sh`, `/reload`, `/gunnar debug`. The ammo `class=6 subclass=3` for bullets should come back, and `kind=bullet` (subclass 2 for arrows).
2. Fight 3-4 mobs, then the Ammo screen should show a shots-per-minute line.
3. At a gunsmith or general goods vendor, the restock card should appear to the right of the merchant window.
4. Try to delete one bullet: you should get the addon's dialog, not Blizzard's. Allow it, drag it out again, and Blizzard's dialog should appear.
5. Sell a stack of bullets: the Buy back prompt should appear and return them.
6. Once Gunnar has a pet: happiness warnings, the food order and the Feed Pet button, in one press.
7. Watch for "action blocked" messages after the delete guard (see Risks).

## Risks and assumptions

- **Delete guard and taint:** it post-hooks `StaticPopup_Show` and closes Blizzard's dialog from addon code. That's the usual pattern, but under Forever's restrictions it should be confirmed that Blizzard's own delete still works afterwards (checklist 4 and 7). If it doesn't, turn the guard off in Protection.
- **Buff food detection** reads "well fed" from the English tooltip. **Upgrade detection** for a quiver in your bags reads "<n> Slot" from the English tooltip.
- **Default ammo stack** is 200 when the item's stack size isn't cached yet.
- **No key binding** for the Feed Pet button in v0.1. Tazu's key-capture system wasn't ported, to keep scope.
- **No website** (`docs/` holds only the API check). The brief didn't ask for one.
- **Brief details:**
  - "Warn before the pet gets unhappy" means a warning at Content, because there's no finer value.
  - "Lock the equipped quiver" means a protection reason (tooltip, delete and sell guards) plus the opt-in Clean Up flag, since items can't be truly locked.

## Not in v0.1 (v0.2 and nice-to-haves, per the brief)

- The quiver and pouch upgrade table with sources, and the recipe helper. v0.1 only spots an upgrade already in your bags.
- The "ready to head out?" check, and keeping bandages on hand.
