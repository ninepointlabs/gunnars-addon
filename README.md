# Gunnar's Addon

The Hunter's supply sergeant for **World of Warcraft: Forever**. It's built for a solo Hunter questing in 30 to 40 minute
sessions far from town, so that ammo, pet food or a full bag never ends a session early. Named for **Gunnar Hartmane**,
Dwarf Hunter of the Alliance, out of Coldridge Valley and Dun Morogh.

It's a sibling of [Tazu's Addon](https://github.com/ninepointlabs/tazus-addon) (Shaman),
[Andric's Addon](https://andricsaddon.myazerothlife.com) (Priest),
[Parzelle's Addon](https://parzelles-addon.myazerothlife.com) (Mage) and
[Tristan's Addon](https://tristans-addon.myazerothlife.com) (Paladin), from the makers of [My Azeroth Life](https://myazerothlife.com).

> **Status:** [v0.1.0](https://github.com/ninepointlabs/gunnars-addon/releases/tag/v0.1.0) is out (ammo warnings, restock nudge, pet food helper, item protection, Needs attention). Not yet tested in game; screenshots will come once Gunnar has logged a session with it.

- WoW Forever only (`WOW_PROJECT_ID 18`), Interface `16001`. No Ace3; Blizzard API only. MIT.
- What the Forever API can and can't read for this addon is in [docs/API-CHECK.md](docs/API-CHECK.md).

## Contents

- [Install](#install)
- [Getting started](#getting-started)
- [Features](#features)
- [What it can't do (and why)](#what-it-cant-do-and-why)
- [Slash commands](#slash-commands)
- [For developers](#for-developers)
- [License and credits](#license-and-credits)

## Install

### With OmaForge (Linux)

Search for "gunnar" in OmaForge, or:

```sh
omaforge install -c forever github:ninepointlabs/gunnars-addon
omaforge update -c forever          # later versions
```

### By hand (any OS)

Download the zip from [GitHub Releases](https://github.com/ninepointlabs/gunnars-addon/releases) and unzip it so the folder is
`World of Warcraft/_forever_/Interface/AddOns/GunnarsAddon`. From a checkout, `tools/install-dev.sh` copies only the files WoW needs.

## Getting started

1. Log in on your Hunter and type `/gunnar` (or `/hunter`).
2. The small **Needs attention** panel shows on screen. Drag it where you like, or turn it off in Settings › General.
3. Fight a few mobs. After about a minute of logged combat, the ammo warning also shows how many minutes of combat your ammo lasts at your pace.
4. Once your pet is out, the **Feed Pet** button appears next to the panel. Shift-drag it to move it.

## Features

The window has five screens: **Home** · *Supplies:* Ammo, Pet · *Bags:* Protection · Settings (with About, named for Gunnar).

- **Ammo warnings.** Low-ammo and "almost out" warnings with shots left and an estimate of combat minutes left, learned from your own
  usage. The thresholds are configurable (shots and minutes). It warns when the ammo doesn't fit the weapon (arrows for bows and
  crossbows, bullets for guns), when no ammo is equipped but you carry some, and when your quiver or pouch is the wrong kind.
- **Restock nudge.** When you talk to a merchant, a small card next to its window lists the ammo for your weapon and the food your
  pet eats that it sells, with a suggested amount: fill your quiver or pouch (slots × stack size, or four stacks without one), and
  top up pet food to your target. Optional **Buy** buttons (off by default) buy the suggested amount in one click.
- **Pet food helper.** It watches your pet's happiness (Happy / Content / Unhappy) and loyalty, warns at Content and alerts at
  Unhappy (an unhappy pet does less damage and can leave). It lists the food in your bags your pet will eat and picks the one to feed
  next: food you can't eat comes first, then the cheapest plain food. Buff food ("Well Fed") is kept for you, and so is raw meat for
  Cooking if you turn that on. It warns when food runs low. The optional **Feed Pet** button feeds that food in one press, out of combat.
- **Item protection.** Ammo, quivers and pouches, and pet food (plus anything you lock with `/gunnar protect`) get a "Protected"
  tooltip line. Deleting one asks first. If one gets sold, you're offered **Buy back** at once. Other addons can call
  `GunnarsAddon_IsProtected(bag, slot)`. Optionally, Blizzard's Clean Up can skip your quiver bag.
- **Needs attention.** One small on-screen panel, and the same list on Home: low ammo, low or no pet food, an unhappy or disloyal
  pet, the wrong ammo type, and a quiver or pouch upgrade in your bags. Click it to open the window.

## What it can't do (and why)

Forever runs Blizzard's newer addon restrictions. The details are in [docs/API-CHECK.md](docs/API-CHECK.md).

- **No combat log for addons**, so the addon can't count shots directly. It compares your ammo before and after each fight instead.
  The estimate counts combat minutes, not travel time.
- **Pet happiness has only three steps** in the API, so there's no "unhappy in 4 minutes".
- **Sales and deletes can't be blocked** by an addon without breaking Blizzard's bags. The addon offers Buy back right after a sale.
  For deletes, it closes the dialog and asks first; then you drag the item out again.
- Junk-seller and bag-sort addons only respect protection if their authors call `GunnarsAddon_IsProtected`. Blizzard's own
  Sell All Junk only sells grey items, so it never touches ammo, quivers or pet food.
- Everything that acts (Buy, Buy back, Feed Pet) needs your click. One click = one action. Nothing happens by itself.

## Slash commands

| Command | What it does |
|---|---|
| `/gunnar` (or `/hunter`) | Open or close the window |
| `/gunnar ammo` · `pet` · `protection` · `settings` · `about` | Open a screen |
| `/gunnar protect <item>` · `unprotect <item>` | Lock or unlock an item (shift-click it into the chat line) |
| `/gunnar panel` | Show or hide the Needs attention panel |
| `/gunnar feed` | Move the Feed Pet button back to its default spot |
| `/gunnar reset-usage` | Clear the ammo usage history |
| `/gunnar debug` | Print what the addon reads right now (weapon, ammo ids and subclass, pet) |

No key bindings, no `Bindings.xml`, no macros of yours are touched.

## For developers

```
Core/        Init, DB (SavedVariables GunnarsAddonDB / GunnarsAddonCharDB), Boot (events, slash)
Modules/     Items, Ammo, Pet, Merchant, Protect, Attention
UI/          Widgets, Main, Panels/*, AttentionPanel, FeedButton, MerchantCard, Minimap
tests/       run.lua + wow_mock.lua (strict headless WoW mock)
tools/       install-dev.sh
docs/        API-CHECK.md (Step 0: what the Forever API can read)
```

```sh
lua5.1 tests/run.lua                            # headless tests
tools/install-dev.sh                            # copy into …/_forever_/Interface/AddOns/GunnarsAddon
```

Releases are built by `.github/workflows/release.yml` (BigWigs packager) on a `v*` tag. Tags and releases happen only with Tim's
explicit OK. Before any tag, re-run `omaforge clients` and update `## Interface` in both `.toc` files if it changed.

## License and credits

MIT © Nine Point Labs.
Gunnar's Addon is an unofficial fan project, not affiliated with or endorsed by Blizzard Entertainment.
World of Warcraft and Warcraft are trademarks of Blizzard Entertainment, Inc.
