<p align="center"><img src="media/logo.jpg" alt="Paladin Forge – Addon Schmiede: Paladin" width="320"></p>

# Paladin Forge (Addon Schmiede: Paladin) – all Paladin addons for WoW: Forever in one menu

[![Discord](https://img.shields.io/badge/Discord-Forever--Addons-5865F2?logo=discord&logoColor=white)](https://discord.gg/uEaAeNwx8R)

> 💬 **Help, bugs & ideas:** join our Discord server **[Forever-Addons](https://discord.gg/uEaAeNwx8R)**.
> 🇩🇪 Deutsche Beschreibung weiter unten.

Choose your role – **Healer, Tank or Retribution** – and Paladin Forge switches on the matching modules. One menu, one minimap button, one language setting for everything.

<p align="center"><img src="screenshots/forge-menu.png" alt="Paladin Forge menu" width="420"></p>

## Modules

| Module | What it does | Healer | Tank | Retribution |
|---|---|:---:|:---:|:---:|
| **Paladin Healer** | Party & raid frames, click healing, incoming heals, cleanse | ✅ | | |
| **Paladin Debuffer** | Poison, disease, magic & snares on you and your group – one click to cleanse | | ✅ | ✅ |
| **Paladin Tank** | Tank rotation helper, single target / AoE, cooldown bar, warnings | | ✅ | |
| **Paladin Seals** | Seal arc next to your character (swing timer, clickable seals), seal slots, Judgement button, Unsealed Wrath stacks + swap hint | ✅ | ✅ | ✅ |
| **Paladin Guide** | In-game guides: Protection, Holy, Shockadin, Retribution | ✅ | ✅ | ✅ |

Every module can also be switched on or off by hand in the menu.

## Features

- **Role switch:** Healer, Tank or Retribution – the matching modules start after a UI reload.
- **One minimap button:** left click opens the menu, right click opens a quick menu with every module and every guide.
- **One language for all modules:** automatic, German or English.
- **Shared memory:** learned cooldowns and seal duration are shared between Paladin Tank and Paladin Seals.
- **No double warnings:** "No seal!" only appears once, even with Paladin Tank and Paladin Seals running.
- **Paladin Guide with four specs:** talent tree with the build marked, rotation, cooldowns, leveling path with your level highlighted, stat priority, buffs and pre-raid BiS with item icons and check marks.
  - Protection 0/35/16 · Holy 31/7/13 · Shockadin 23/0/28 · Retribution 12/8/31 (Unsealed Wrath)
- Your existing settings of the single addons are kept.

<p align="center"><img src="screenshots/guide-talents.png" alt="Paladin Guide – talents" width="720"></p>

<p align="center">
  <img src="screenshots/tank-settings.png" alt="Paladin Tank settings" width="300">
  <img src="screenshots/seals-settings.png" alt="Paladin Seals settings" width="280">
</p>

## Installation

There are two versions – use **only one** of them:

**A) Core + modules (`PaladinForge-x.y.z.zip`)**
1. Copy the six folders `PaladinForge`, `HeilHelfer`, `LaeuternHelfer`, `SchutzHelfer`, `SiegelHelfer` and `TankGuide` into
   `World of Warcraft\_forever_\Interface\AddOns\`.
2. Log in, choose your role, press **Reload UI**.

**B) All in one folder (`PaladinForgeAIO-x.y.z.zip`)**
1. Remove the six folders above if you had them.
2. Copy the single folder `PaladinForgeAIO` into `Interface\AddOns\`.

Both versions warn you in chat if the other version or single addons are still active.

## Commands

| Command | Effect |
|---|---|
| `/paladin` | Open/close the menu (also `/pala`, `/forge`) |
| `/paladin heal \| tank \| ret` | Choose your role |
| `/paladin status` | Modules and their state |
| `/paladin minimap` | Minimap button on/off |
| `/paladin reset` | Reset positions |
| `/tankguide holy \| shock \| ret \| prot` | Open a guide |

The single modules keep their own commands: `/hh`, `/lh`, `/prottank`, `/seals`, `/tankguide`.

---

## Deutsch

Wähle deine Rolle – **Heilen, Tank oder Vergelter** – und Addon Schmiede: Paladin schaltet die passenden Module ein: **Heil-Helfer**, **Läutern-Helfer**, **Schutz-Helfer**, **Siegel-Helfer** und den **Paladin-Guide** (Schutz, Heilig, Schockadin, Vergelter). Ein Menü, ein Minimap-Knopf, eine Sprache für alles. Deine bisherigen Einstellungen der Einzel-Addons bleiben erhalten.

**Installation:** Entweder die sechs Ordner aus `PaladinForge-x.y.z.zip` **oder** den einen Ordner aus `PaladinForgeAIO-x.y.z.zip` nach `Interface\AddOns` kopieren – nicht beides. Im Spiel `/paladin` eingeben, Rolle wählen, **Neu laden** drücken.

**Befehle:** `/paladin` (Menü), `/paladin heilen | tank | vergelter`, `/paladin status`, `/paladin minimap`, `/tankguide heilig | schock | vergelter | schutz`.

Hilfe, Fehler und Ideen: **[Discord](https://discord.gg/uEaAeNwx8R)**.

---

## Project

| Folder | Content |
|---|---|
| `PaladinForge/` | Core: menu, roles, minimap button, shared language and memory |
| `HeilHelfer/` | Paladin Healer |
| `LaeuternHelfer/` | Paladin Debuffer |
| `SchutzHelfer/` | Paladin Tank |
| `SiegelHelfer/` | Paladin Seals |
| `TankGuide/` | Paladin Guide (folder name kept so settings stay) |
| `tools/build-aio.py` | Builds the all-in-one folder `PaladinForgeAIO` from the folders above |

Build the all-in-one version: `python3 tools/build-aio.py . out` → `out/PaladinForgeAIO`.

Guide sources: Wowhead, Method.gg, Timesaver.gg, Conquestcapped (WoW: Forever patch 1.60.1).

**More Paladin addons as single downloads:** [Paladin Healer](https://www.curseforge.com/wow/addons/paladin-healer) · [Paladin Debuffer](https://www.curseforge.com/wow/addons/paladin-debuffer) · [Paladin Seals](https://www.curseforge.com/wow/addons/paladin-seals)

License: MIT · Author: Goromier
