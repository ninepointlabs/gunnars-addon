# STATUS: Gunnar's Addon (2026-12-06)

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
