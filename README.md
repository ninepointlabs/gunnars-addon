# Gunnar's Addon

The full Hunter companion for **World of Warcraft: Forever**. It started as a supply sergeant (ammo, pet food, a full bag) and
now covers what a young Hunter needs in play: your aspect and tracking, your pet, the dead zone, a bar of the right food, drink
and potions, a trainer note when you level, and simple guides. Every feature has its own switch. Named for **Gunnar Hartmane**,
Dwarf Hunter of the Alliance, out of Coldridge Valley and Dun Morogh.

It's a sibling of [Tazu's Addon](https://github.com/ninepointlabs/tazus-addon) (Shaman),
[Andric's Addon](https://andricsaddon.myazerothlife.com) (Priest),
[Parzelle's Addon](https://parzelles-addon.myazerothlife.com) (Mage) and
[Tristan's Addon](https://tristans-addon.myazerothlife.com) (Paladin), from the makers of [My Azeroth Life](https://myazerothlife.com).

> **Status:** v0.2.0 is in review (the full Hunter companion). [v0.1.0](https://github.com/ninepointlabs/gunnars-addon/releases/tag/v0.1.0) is the current release. Not yet tested in game.

- WoW Forever only (`WOW_PROJECT_ID 18`), Interface `16001`. No Ace3; Blizzard API only. MIT.
- What the Forever API can and can't read for this addon is in [docs/API-CHECK.md](docs/API-CHECK.md). The research behind
  v0.2.0 is in [research/](research/).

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
2. Open **Settings › Features** and turn on what you want. A new character starts with everything on except the Auto Shot
   bar (Forever has its own swing timer). If you used v0.1.0, everything you had stays the same and the new bars and
   reminders start off.
3. The small **Needs attention** panel shows on screen. Drag it where you like.
4. The **Hunter bar** and **consumables bar** sit above your action bars. Drag them while unlocked; `/gunnar bars` puts them back.

## Features

The window has these screens: **Home** · *Supplies:* Ammo, Pet · *Hunter:* Learn the Hunter · *Bags:* Protection ·
Settings (Features, General, Warnings, Merchant, Bars, What's new, About). A screen whose feature is off is hidden.

Every feature has its own switch in **Settings › Features**. Off means fully off: no events, no frames, no OnUpdate, no
warnings or chat lines.

| Switch | Default (new / from v0.1.0) | What it does |
|---|---|---|
| Ammo warnings | on / as before | Low and almost-out warnings with shots and combat minutes left, wrong ammo, wrong quiver or pouch, an upgrade in your bags, and a better ammo tier or a bigger vendor quiver for your level. |
| Restock card at merchants | on / as before | The ammo and pet food a merchant sells for you, with a suggested amount: the best ammo tier you can use. Optional Buy buttons (off by default). |
| Pet happiness and food warnings | on / as before | Content, unhappy, losing loyalty, dead, low food. |
| Feed Pet button | on / as before | One press, out of combat, feeds the food marked Feed next (food you can't eat first, buff food last). |
| Consumables bar | on / off | Food, drink, bandage, healing and mana potion: the best one you carry, one press uses that stack. Ammo cell (equips the right ammo when your slot is empty or wrong) and pet food cell (same as Feed Pet). |
| Hunter bar | on / off | Aspect (left: Hawk or Monkey, right: Cheetah, middle: Monkey), Hunter's Mark, pet (revive if dead, call if away, else Mend Pet), tracking (left and right). |
| Dead zone warning | on / off | A short line: dead zone (step back), melee range, in range, too far. Shows nothing when the game won't say. |
| Auto Shot bar | off / off | Fills between Auto Shots from Forever's own shot event; marks the half second when moving delays the shot. |
| Reminders | on / off | Out of combat: no aspect, a travel aspect on, no tracking, your pet not out, the level 10 pet quest step. One chat line if a fight starts with Cheetah or Pack on. |
| Trainer note at level up | on / off | One chat line listing the new Hunter spells waiting at your trainer. |
| Learn the Hunter screen | on / on | The three specs, pets made simple, aspects, stings and traps, weapons and ammo by level, spells by level, class quests. |
| Item protection | on / on | Ammo, quivers, pet food and items you lock: ask before deleting, Buy back after a sale. Public `GunnarsAddon_IsProtected(bag, slot)`. |
| "Protected" line on tooltips | on / as before | A line on the tooltip of every protected item. |
| Needs attention panel | on / as before | One small on-screen list; click it to open the window. |
| Minimap button | on / as before | Opens the window. |

Everything that acts (a bar button, Feed Pet, Buy, Buy back) needs your click. One press is one action. Buttons change only
out of combat; a button switch flipped in combat applies when combat ends.

## What it can't do (and why)

Forever runs Blizzard's newer addon restrictions. The details are in [docs/API-CHECK.md](docs/API-CHECK.md).

- **No combat log for addons.** Ammo usage is learned from your ammo count before and after each fight, so the estimate
  counts combat minutes, not travel time. The Auto Shot bar uses Forever's own shot event instead.
- **Your auras are hidden in combat.** The aspect shown in a fight is the last one seen out of combat or cast by you.
- **No sting, trap or cooldown timers.** Enemy auras are hidden in combat, so any timer would be a guess.
- **Pet happiness has only three steps** in the API, so there's no "unhappy in 4 minutes".
- **Sales and deletes can't be blocked** by an addon. The addon offers Buy back right after a sale and asks before a delete.
  Junk-seller and bag-sort addons only respect protection if their authors call `GunnarsAddon_IsProtected`.
- **Buttons only change out of combat** (Blizzard rule). In a fight they keep what they had; counts still update.

## Slash commands

| Command | What it does |
|---|---|
| `/gunnar` (or `/hunter`) | Open or close the window |
| `/gunnar ammo` · `pet` · `learn` · `protection` · `settings` · `features` · `news` · `about` | Open a screen |
| `/gunnar protect <item>` · `unprotect <item>` | Lock or unlock an item (shift-click it into the chat line) |
| `/gunnar panel` | Show or hide the Needs attention panel |
| `/gunnar feed` | Move the Feed Pet button back to its default spot |
| `/gunnar bars` | Move the Hunter bar, consumables bar and Auto Shot bar back to their default spots |
| `/gunnar reset-usage` | Clear the ammo usage history |
| `/gunnar debug` | Print what the addon reads right now (weapon, ammo, pet, aspect, tracking, Auto Shot, features on) |

No key bindings, no `Bindings.xml`, no macros of yours are touched.

## For developers

```
Core/        Init, DB (SavedVariables + v0.1.0 migration), Features (one switch per feature), Boot (gated events, slash)
Data/        Hunter.lua (spells, aspects, tracking, ammo, quivers, pet quest, consumables, guides; every row sourced)
Modules/     Items, Spells, Ammo, Pet, Consumables, Merchant, Protect, Hunter, Attention
UI/          Widgets, SecureBar, Main, Panels/*, AttentionPanel, FeedButton, HunterBar, ConsumablesBar, AutoShot,
             MerchantCard, Minimap
tests/       run.lua + v020.lua + wow_mock.lua (strict headless WoW mock)
tools/       install-dev.sh, check-data.lua
research/    NOTES.md, sources.md, ADDON-SURVEY.md (v0.2.0 research)
docs/        API-CHECK.md (what the Forever API can read)
```

```sh
lua5.1 tests/run.lua                            # headless tests
lua5.1 tools/check-data.lua                     # data and plain-text check
tools/install-dev.sh                            # copy into …/_forever_/Interface/AddOns/GunnarsAddon
```

Releases are built by `.github/workflows/release.yml` (BigWigs packager) on a `v*` tag. Tags and releases happen only with Tim's
explicit OK. Before any tag, re-run `omaforge clients` and update `## Interface` in both `.toc` files if it changed.

## License and credits

MIT © Nine Point Labs.
Gunnar's Addon is an unofficial fan project, not affiliated with or endorsed by Blizzard Entertainment.
World of Warcraft and Warcraft are trademarks of Blizzard Entertainment, Inc.
