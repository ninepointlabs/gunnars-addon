# Step 0: what the WoW Forever addon API can read (Hunter supplies and play)

Checked 2026-12-06 for Gunnar's Addon v0.1, and again on 2026-12-12 for v0.2.0 (see "v0.2.0 additions" at the end).

## How this was checked

- **Client on TUF:** `omaforge clients` reports Forever **1.60.1.71309**, Interface **16001**, `WOW_PROJECT_ID 18` (same as Tazu's Addon).
- **Blizzard's own UI code for that exact build:** the `forever` branch of the community mirror
  [Gethe/wow-ui-source](https://github.com/Gethe/wow-ui-source/tree/forever), commit `e52e9b1` ("1.60.1 (71309)", 2026-12-05).
  I read two things there:
  - `Blizzard_APIDocumentationGenerated/*.lua`: Blizzard's machine-readable API list, with the secret-value and restriction flags.
  - The Forever ("Camelot") UI files that show how Blizzard's own frames use these calls: the paper doll ammo slot, the pet happiness
    icon, the merchant frame, bags, and the delete dialog.
- **Not yet checked in the live client.** Nothing was run in game. A function that Blizzard's own Forever UI calls is
  treated as present. Anything that depends on runtime behaviour, like secret values in combat, is marked **verify in game** below.

Legend: **Yes** = readable, and Blizzard's Forever UI uses it. **Partly** = readable with a limit. **No** = not possible for an
addon. **Verify** = should work, but only an in-game test can confirm it.

## Summary

| Need | Readable? | How |
|---|---|---|
| Ammo count (ammo slot) | **Yes** | `GetInventoryItemCount("player", INVSLOT_AMMO)` with `INVSLOT_AMMO = 0`. The paper doll's ammo slot uses exactly this. |
| Which ammo is equipped | **Yes** | `GetInventoryItemID("player", 0)` / `GetInventoryItemLink`. Item class 6 (Projectile). |
| Does the character use ammo | **Yes** | `UnitUsesAmmo("player")`, `C_PaperDollInfo.AmmoNeeded()` |
| Ranged weapon type (bow, gun, crossbow) | **Yes** | `GetInventoryItemID("player", INVSLOT_RANGED = 18)` → `C_Item.GetItemInfoInstant` subclass (`Enum.ItemWeaponSubclass` Bows 2, Guns 3, Crossbow 18, Thrown 16, Wand 19) |
| Arrow vs bullet | **Yes, verify ids** | Projectile subclass from `GetItemInfoInstant` (classic ids 2 = Arrow, 3 = Bullet). Forever's API docs have no projectile-subclass enum, so the addon also compares the localized subclass name from `C_Item.GetItemSubClassInfo(6, n)`. |
| Ammo in the quiver or pouch, and ammo in bags | **Yes** | `C_Container.GetContainerNumSlots` / `GetContainerItemInfo` for bags 0-4 |
| Equipped quiver or pouch, and its slots | **Yes** | `C_Container.ContainerIDToInventoryID(bag)` → `GetInventoryItemID` → item class 11 (Quiver), subclass 2 Quiver / 3 Ammo pouch (`Enum.ItemQuiverSubclass`); slot count from `GetContainerNumSlots` |
| Quiver speed bonus | **Partly** | `GetRangedHaste()` returns `quiverHaste`, but it is **SecretWhenUnitStatsRestricted**. Read it out of combat only. The per-item bonus is only in tooltip text. |
| Ranged attack speed | **Partly** | `UnitRangedDamage("player")` is **SecretWhenUnitStatsRestricted**. Not needed: usage is measured from the ammo count instead. |
| Shots fired | **Yes (corrected 2026-12-12)** | No combat log for addons in Forever, but Forever's own `PLAYER_SWING` event fires once per Auto Shot (swingType 2) and `UNIT_SPELLCAST_SUCCEEDED` fires for spell 75. The v0.1 line here ("no per-shot event") was wrong. The ammo estimate still compares the ammo count at the start and end of each fight; see v0.2.0 additions. |
| Pet happiness | **Yes, 3 levels only** | `C_PetInfo.GetPetHappiness()` → `happiness` (1 Unhappy, 2 Content, 3 Happy), `damagePercentage`, `loyaltyRate`. Event `UNIT_HAPPINESS`. Blizzard's own pet happiness icon uses this. |
| Pet happiness as a number (time until unhappy) | **No / verify** | The API only gives the 3 levels. `Enum.PowerType.Happiness = 27` exists, but `UnitPower` is **SecretWhenUnitPowerRestricted** and Blizzard's UI doesn't use it. Untested. |
| Pet loyalty (will it leave) | **Yes** | `loyaltyRate` from `GetPetHappiness` (below 0 = losing loyalty) and `C_PetInfo.GetPetLoyalty()` |
| Pet diet | **Yes** | `C_PetInfo.GetPetFoodTypes()` → localized diet names (Meat, Fish, Bread...) |
| Will the pet eat this item | **Yes** | `C_PetInfo.CanPetEatItem(itemID)`. Blizzard's own "feed pet" bag highlight uses it. |
| Have a hunter pet | **Yes** | `HasPetUI()` → `hasUI, isHunterPet`; `UnitExists("pet")`; event `UNIT_PET` |
| Feed the pet | **Yes (one click = one feed)** | Feed Pet is spell **6991** (`FEED_PET_SPELL_ID` in Blizzard's Forever code). A secure button with `/cast Feed Pet` + `/use <bag> <slot>`, out of combat. Blizzard's gamepad path does `PickupContainerItem` then `C_Item.DropItemOnUnit("pet")`. |
| Merchant inventory | **Yes** | `GetMerchantNumItems()`, `C_MerchantFrame.GetItemInfo(i)` (name, price, stackCount, numAvailable, isPurchasable, isUsable, hasExtendedCost), `GetMerchantItemID(i)`, `GetMerchantItemLink(i)`, `GetMerchantItemMaxStack(i)`. Events `MERCHANT_SHOW` / `MERCHANT_UPDATE` / `MERCHANT_CLOSED`. |
| Buy from a merchant | **Yes (from a click)** | `BuyMerchantItem(index, quantity)`; Blizzard's merchant frame calls it the same way. |
| Bag item info | **Yes** | `C_Container.GetContainerItemInfo` (stackCount, itemID, hyperlink, quality, isLocked), `C_Item.GetItemInfo` (sell price, stack size, level), `C_Item.GetItemCount` |
| Bank contents | **Partly** | Only while the bank is open. Not needed for v0.1; matters for v0.2's recipe helper. |
| Sell hook | **Partly** | Selling goes through `C_Container.UseContainerItem` (right-click at a merchant) or `SellCursorItem`. An addon can only **post-hook** these (`hooksecurefunc`). It **can't cancel a sale** without tainting Blizzard's bag frame. **Work-around:** watch the buyback list (`GetNumBuybackItems`, `GetBuybackItemLink`) and offer a one-click **Buy back** (`BuybackItem`) when a protected item was sold. |
| Delete hook | **Partly** | `DELETE_ITEM_CONFIRM` → Blizzard's `StaticPopup_Show("DELETE_ITEM", name, nil, { itemGUID })`. An addon can post-hook `StaticPopup_Show`, close that dialog, and ask first. `DeleteCursorItem` and `C_Item.DeleteItem` are **HasRestrictions**, so the addon never deletes anything itself. After you confirm, you drag the item out again. |
| Bag sort hook | **Partly** | Blizzard's Clean Up (`C_Container.SortBags`) has no per-item lock. The only per-bag control is `C_Container.SetBagSlotFlag(bag, Enum.BagSlotFlags.DisableAutoSort, true)`, the same as "Ignore this bag" in the bag menu. |
| Blizzard "Sell All Junk" | **Safe by design** | `C_MerchantFrame.SellAllJunkItems()` sells **Poor (grey)** items only. Ammo, quivers and pet food are white or better, so they are never sold. |

## Gaps (what the addon can't do, and what it does instead)

1. **No exact "shots left" or "minutes left" from the game.** There is no combat log and no per-shot event. The addon learns your
   usage from the ammo count before and after each fight (shots per minute of combat). Until a few fights are logged, it shows
   only the shot count. The estimate counts combat minutes, not wall-clock minutes.
2. **Pet happiness has only 3 steps.** The addon can't say "unhappy in 4 minutes". It warns at **Content** (feed soon) and alerts
   at **Unhappy** or when loyalty is falling. A numeric value via `UnitPower(pet, 27)` is untested and may be secret, so v0.1
   doesn't use it.
3. **Selling and deleting can't be blocked.** An addon can't cancel a vendor sale without breaking Blizzard's bag frame. For
   sales, the addon flags it at once and offers **Buy back**. For deletes, it closes Blizzard's dialog and asks you to confirm
   first; then you drag the item out again. The addon itself never deletes, sells or buys without your click.
4. **Third-party junk sellers and bag sorters don't share a lock standard.** v0.1 exposes a public check,
   `GunnarsAddon_IsProtected(bag, slot)` / `GunnarsAddon_IsItemProtected(itemID)`, but other addons won't call it unless their
   authors add support. For Blizzard's Clean Up, the addon can mark the quiver's bag "Ignore this bag" (opt-in). Blizzard's
   own Sell All Junk never touches these items (see the table).
5. **Quiver haste and ranged speed are secret while unit stats are restricted.** They are read out of combat only, and are
   not needed for v0.1.
6. **Projectile subclass ids aren't in Forever's API docs.** v0.1 uses the classic ids (2 Arrow, 3 Bullet) and falls back to
   the localized subclass name. Verify with one arrow and one bullet in game.
7. **Food quality for the pet.** In Classic, food far below the pet's level gives less happiness. Forever's rule isn't
   documented, so v0.1 doesn't guess. It sorts by "useless to you first, then cheapest". Buff food you'd eat yourself, and
   raw meat you'd cook (optional), go last.
8. **Bank isn't readable unless it's open.** This only affects v0.2's recipe helper.

## Verify in game (first session)

- `GetInventoryItemCount("player", 0)` in combat: a real number or a secret? The addon only reads it before and after combat,
  so it works either way.
- One arrow and one bullet: `select(7, C_Item.GetItemInfoInstant(id))` should return 2 and 3. `/gunnar debug` prints this.
- The Feed Pet button's `/cast Feed Pet` + `/use bag slot` feeds the pet in one press.
- The delete guard closes Blizzard's dialog for protected items, and the next delete after "Allow" goes through normally.
- After selling a protected item, **Buy back** returns it.
- Gunnar has no pet yet (level 8 on Dec 6). The pet features stay quiet until he has one.

## v0.2.0 additions (checked 2026-12-12)

Checked against `Blizzard_APIDocumentationGenerated` on the `forever` branch of
[Gethe/wow-ui-source](https://github.com/Gethe/wow-ui-source/tree/forever), commit `733304d` ("1.60.1 (71346)", 2026-12-09),
plus the in-game reports collected in `research/ADDON-SURVEY.md` section 3. Nothing below was tested in game.

| Need (feature) | Readable? | How |
|---|---|---|
| Auto Shot timing (`autoShot`) | **Yes, verify** | `PLAYER_SWING` (payload `swingDuration`, `swingType`; no secret flag; `SwingTimerDocumentation.lua`). swingType 2 = ranged. Backup anchor: `UNIT_SPELLCAST_SUCCEEDED` for "player", spell 75 (payload can be secret; the addon checks). `START_AUTOREPEAT_SPELL` / `STOP_AUTOREPEAT_SPELL` (no payload) for on and off. `UNIT_SPELLCAST_FAILED_QUIET` spell 75 when moving delays the shot. |
| Ranged speed | **Partly** | `UnitRangedDamage` is SecretWhenUnitStatsRestricted. The addon learns it per weapon out of combat and uses `PLAYER_SWING`'s duration in combat. Forever ships its own swing timer, so the addon's bar is off by default. |
| Dead zone (`deadZone`) | **Yes, verify** | `C_Spell.IsSpellInRange("Auto Shot" / a melee spell, "target")` (no secret returns) plus `CheckInteractDistance("target", 3)` (no secret return; SecretArguments AllowedWhenUntainted, the addon passes a plain unit token) to tell "too close" from "too far". Any nil answer shows nothing. |
| Your aspect (`hunterBar`, `reminders`) | **Out of combat only** | `C_UnitAuras.GetAuraDataBySpellName("player", name, "HELPFUL")` is SecretWhenUnitAuraRestricted. The addon reads it out of combat and follows your own aspect casts (`UNIT_SPELLCAST_SUCCEEDED`, player, spell id checked for secrets) in combat. Hidden = "hidden", never a guess. |
| Known spells | **Yes** | `C_SpellBook.IsSpellKnown(rank 1 id)` and `C_Spell.GetSpellInfo(name)` (answers only for spells you know; verify). Only rank 1 ids are in the data, so names are the main key. |
| Tracking (`hunterBar`, `reminders`) | **Yes** | `C_Minimap.GetNumTrackingTypes` / `GetTrackingInfo(i)` (name, active; no secret flags), event `MINIMAP_UPDATE_TRACKING`. The addon never switches tracking by itself; the Hunter bar casts the Track spell from your click. |
| Pet quest steps (`reminders`, Learn) | **Yes** | `C_QuestLog.IsQuestFlaggedCompleted(questID)`. Quest ids from Wowhead's Forever quest data (research S9). |
| Pet loyalty and training points (Pet screen) | **Yes** | `C_PetInfo.GetPetLoyalty()` (loyalty name, may return nothing) and `C_PetInfo.GetPetTrainingPoints()` (total, used). |
| Hostile target, mounted | **Yes** | `UnitCanAttack("player", "target")`, `UnitIsDead`, `IsMounted()`. |
| Secure buttons (Hunter bar, consumables bar, Feed Pet) | **Yes (out of combat)** | `SecureActionButtonTemplate` with `type=macro` and the addon's own macrotext, set out of combat only. The pet button uses macro conditions (`[@pet,dead]`, `[nopet]`) that the game checks when you press it. |

### v0.2.0 gaps

1. **Auras and cooldown lengths are hidden in combat.** The aspect shown in combat is the last one read out of combat or seen
   cast by you. If you lose an aspect in combat without casting (death, a dispel), the addon only notices after combat.
2. **`PLAYER_SWING` per shot is from docs and one author's beta test**, not our own client. If it doesn't fire, the bar falls
   back to spell 75 and the learned weapon speed.
3. **The dead zone needs `CheckInteractDistance` to work on a hostile target.** It has no secret flag, but retail
   restricts it in combat; if Forever does too, the line shows "In range" and "Melee range" only, never "Dead zone".
4. **No sting, trap or cooldown timers.** Enemy auras are secret in combat and there's no combat log, so any timer would be a
   guess (research/ADDON-SURVEY.md section 6).
5. **The ammo estimate still uses the before-and-after count.** Counting `PLAYER_SWING` per shot would be more exact, but it
   isn't verified that every shot fires exactly one event, so v0.2.0 doesn't change a working feature on a guess.

### Verify in game (v0.2.0)

- `/gunnar debug` while Auto Shot runs: `swingEvent=true` means `PLAYER_SWING` drove the bar; `autoShotSpeed` shows the
  learned speed.
- Stand 6 yards from a mob: the dead zone line should say "Dead zone: step back". Note whether it works in combat.
- Cast Aspect of the Cheetah, pull a mob: one chat line "Aspect of the Cheetah is on in a fight".
- Hunter bar pet button: with the pet out it mends, dismissed it calls, dead it revives.
- Consumables bar: each cell uses the item its tooltip names; the ammo cell equips arrows after you swap to a bow.
- `C_Spell.GetSpellInfo("Aspect of the Hawk")` returns nothing before you learn it (otherwise the bar would show unlearned
  spells; the rank 1 id check is the backup).
