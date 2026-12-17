<div align="center">

<img src="docs/logo.svg" alt="winposchet logo — a cyan winged fox" width="150">

# winposchet

**A free, all-in-one Windows optimizer — tune, monitor and understand your PC from a single executable.**

Optimization blocks with backup and undo · one-click ready modes · live sensors and PC Score ·
in-game FPS overlay · bottleneck detector · dynamic PDF reports

[![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011%20(64--bit)-0078D4?style=flat-square&logo=windows&logoColor=white)](#requirements-and-download)
[![Editions](https://img.shields.io/badge/editions-Light%20%7C%20Complete-512BD4?style=flat-square)](#requirements-and-download)
[![Price](https://img.shields.io/badge/price-100%25%20free-2ea44f?style=flat-square)](#credits-donations-and-terms)
[![Languages](https://img.shields.io/badge/languages-EN%20%C2%B7%20PT%20%C2%B7%20ES-1f6feb?style=flat-square)](#features)
[![Audit layer](https://img.shields.io/badge/audit%20layer-open%20for%20inspection-f5b301?style=flat-square)](#how-this-repository-works)

[Features](#features) · [Screenshots](#screenshots) · [How this repository works](#how-this-repository-works) ·
[Safety and backup](#safety-and-backup) · [Download](#requirements-and-download) ·
[Documentation](#documentation) · [Credits and terms](#credits-donations-and-terms)

</div>

---

## What is winposchet?

**winposchet** is a Windows optimization and diagnostics application by
**bezerra17**. It brings the tweaks, tools and measurements a PC enthusiast
usually scatters across a dozen utilities — group policies, privacy and
telemetry controls, power plans, network tuning, maintenance, hardware
monitoring, a game overlay and honest performance reports — into one dark,
minimal interface that runs from a single executable, with no installer.

| Principle | What it means in practice |
| --- | --- |
| **Local first** | Optimization, modes, monitoring, overlay, backup and undo run on your PC and send nothing anywhere. |
| **Backup before change** | Original values are saved before anything is modified, and every block can be undone. |
| **Honest numbers** | Success, partial success and failure are reported as they happened; a sensor that cannot be read safely shows a dash, never an invented value. |
| **Administrator only when needed** | One executable opens in normal mode, marks admin-only actions with a padlock, and reopens elevated only when you confirm. |
| **Free for everyone** | 100% free, no account, no login, no telemetry, no paywall. |

> **This repository is the audit layer of winposchet.** Every command the app
> runs and everything it changes on Windows is published here for inspection —
> scripts, registry keys, permissions and network behaviour. The application's
> interface, layout and original ideas are not part of this repository.
> See [how this repository works](#how-this-repository-works).

The only network activity is a discreet update check against this repository
when the app opens, downloads you explicitly select, and the ping/DNS
measurements you ask for. See [local and offline](docs/local-and-offline.md).

## Features

### Optimize

| Feature | Details |
| --- | --- |
| **Optimization blocks** | Eight auditable blocks — group policies (51 policies), games and system, privacy and telemetry, Edge/Explorer/network, no-delay Wi-Fi, no-delay mouse and keyboard, gaming/GPU and cleanup — applied one by one or all at once, always with backup first. |
| **Ready modes** | **Game**, **Balanced**, **Power saver**, **Silent** and **Presentation** switch the whole PC profile in one click; the previous power plan is saved and restored. |
| **WINPOSCHET OTIMIZA** | One-click pre-game routine: standby-memory purge, graceful closing of the programs you mark, and Windows game tuning (power plan, Game Mode, background recording, GPU scheduling) with restore-to-originals. |
| **Games** | Local Steam library scan with per-game profiles — process priority, high-performance power while playing, dedicated GPU, fullscreen-optimization handling and launch options. No login or password is ever requested. |

### Monitor and measure

| Feature | Details |
| --- | --- |
| **Live monitoring** | CPU load graph (1, 5 or 15 minutes), component table with temperature, load, clock and power read from Windows and the graphics driver, memory-and-disk donut, PC Health checklist and a PC Score out of 100. |
| **In-game overlay** | FPS, frametime, 1% and 0.1% lows, CPU/GPU load, RAM and VRAM in an Afterburner-style readout, with a live frametime graph and your choice of colour, position and size. |
| **Bottleneck detector** | A 5-second measurement of the real sensors that ranks what is holding performance back — CPU, GPU, RAM, temperature or monitor — with a concrete suggestion, plus a safe, limited CPU stress test, a light RAM test and a monitor test. |
| **Benchmark** | CPU single/multi-core, memory read and latency, disk sequential and random 4K, and median ping — measured on your machine, with the method stated, and saved for the reports. |

### Report, maintain and personalise

| Feature | Details |
| --- | --- |
| **PDF reports** | Two reports generated 100% locally and adapted to each machine: a short **PC Score report** (score, formula, points earned and missing, item by item) and a **full PC report** (hardware, sensors, health, applied tweaks, backup/undo path and benchmark). Language and accent colour follow your settings. |
| **Maintenance and tools** | Program updates via the official winget, temporary-file and cache cleanup with confirmation, system and disk checks, startup manager, driver tools, Timer Resolution, TCP tuning, cursor packs and Windows features. |
| **Automatic backup** | Original values are saved before anything changes. The Automatic backup page lists every saved backup with date, size and type — optimization, Windows Update, DNS, startup, cursor, game tuning and dated driver backups — and restores from there with confirmation, administrator when the area requires it, and full validation before any value is touched. Invalid backups are shown but never restored over anything. |
| **Personalisation** | English (default), Português and Español across the whole app; an interface colour palette that recolours chart, logo, borders and constellations together, with live preview before you commit; optional coloured border; corner image (none, Kurumi, or your own upload). Settings are remembered between sessions. |
| **Interface** | Responsive layout (icon-only sidebar in narrow windows, cards that use wide screens), a bottom log drawer that opens while work runs, comfortable/compact density, a live header with mode, power plan and Score, constellation intensity with a reduce-motion option, expandable cards, and Ctrl+K quick search across every page. |

## Screenshots

Real screenshots from the application and from the PDF reports it generates
locally (captured on an earlier 2.1.x build; the interface has since gained
the responsive layout, log drawer and Ctrl+K search described above). Hardware values, colours and language follow the PC and the settings
of the person using it — nothing shown here is hardcoded for one machine, and
the reports adapt to each computer at generation time.

### Overview

<p align="center">
  <img src="docs/screenshots/overview.svg" alt="winposchet overview screen" width="920">
</p>

<p align="center"><em>The home screen: live CPU graph, Windows Update status, component table, memory-and-disk donut, PC Health with the PC Score, and the one-click ready modes.</em></p>

The whole machine in sight: a live CPU-load graph over 1, 5 or 15 minutes, a
Windows Update check straight from Microsoft, and a component table —
processor, graphics card, RAM and drive — with temperature, load, clock and
power/usage read from Windows and the graphics driver. Where a sensor cannot
be read safely (CPU temperature needs the optional PawnIO driver), the app
shows an honest dash instead of inventing a number. Below sit the
memory-and-disk donut, recent events, the PC Health checklist with the PC
Score, and the ready modes. The sidebar groups every area: optimization
blocks, maintenance and tools, security and undo, PC Score, games, extras and
trust (backup, statistics, settings and credits).

### Settings

<p align="center">
  <img src="docs/screenshots/settings.svg" alt="winposchet settings screen" width="920">
</p>

<p align="center"><em>Language and interface colour, your way — English, Português or Español, a palette that recolours the whole interface, and a corner image of your choice.</em></p>

English (default), Português and Español apply across the entire app — menus,
tray, dialogs and dynamically built labels included. The colour palette
recolours the chart, logo, borders and constellations together, the coloured
border is optional, and the corner image can be none, Kurumi, or an image of
your own uploaded in Settings (only one at a time, removable back to none).
Every setting is remembered when the app closes and reopens, and the update
check against this repository is one click away.

### Bottleneck detector

<p align="center">
  <img src="docs/screenshots/bottleneck-detector.svg" alt="winposchet bottleneck detector" width="920">
</p>

<p align="center"><em>What is holding performance back right now — measured from the real sensors, with a ranked verdict and a suggestion.</em></p>

The detector measures for 5 seconds — CPU load and busiest core, GPU load,
temperature and VRAM, RAM, and, with the overlay on in a game, FPS, frametime
and 1% low — then ranks the probable cause (CPU, GPU, RAM, temperature or
monitor) and suggests what to do about it. When something cannot be measured,
it says so plainly instead of guessing. The same page holds the safe stress
test (short, limited CPU stress with a stop button and automatic stop), a
light RAM test and the monitor test, with everything written to the log.

### PC Score report (PDF)

<p align="center">
  <img src="docs/screenshots/pc-score-report.svg" alt="winposchet PC Score PDF report" width="520">
</p>

<p align="center"><em>The short report: your PC Score out of 100, the exact formula behind it, and what is missing — item by item.</em></p>

Generated 100% locally, the PC Score report shows the score with its white
crown, the formula used to compute it, how many points were earned and how
many are left, and — on the next page — what is already right on that PC and
what is missing, item by item. The accent colour follows the colour chosen in
Settings, and every value is read from the machine at generation time.

### Full PC report (PDF)

<p align="center">
  <img src="docs/screenshots/full-pc-report.svg" alt="winposchet full PC PDF report" width="520">
</p>

<p align="center"><em>The complete report: the whole PC, not just the score — hardware, sensors, tweaks, backup path and benchmark.</em></p>

The full report covers everything behind the score: complete hardware,
sensors and health, applied tweaks and where the Score came from, the backup
and undo path, and a benchmark (CPU, memory, disk and ping) measured on that
machine with the method stated. Anything that cannot be read safely appears
as a dash — never an invented value.

## How this repository works

winposchet is **half open-source** by design. This repository publishes the
complete audit layer — everything needed to verify what the program does to a
PC — while the product itself stays closed:

| Open here, for inspection | Closed, only in the compiled app |
| --- | --- |
| Every optimization command, extracted from the real app: [`Blocks.cs`](Blocks.cs) and the ten scripts in [`scripts/`](scripts/) | The main application code |
| Every command and registry key, listed in [`commands/`](commands/) | The interface, layout and visual identity |
| The functioning base, summarised in [`base/`](base/) (architecture, admin gate, power modes, update check) | The original ideas — constellations, Score presentation, modes as designed, corner image |
| Permissions, network behaviour and embedded tools: [`docs/permissions.md`](docs/permissions.md), [`docs/network-and-embedded-tools.md`](docs/network-and-embedded-tools.md) | — |
| Credits and terms: [`docs/credits-and-terms.md`](docs/credits-and-terms.md) | — |

In other words: you can audit exactly what winposchet runs, reads and changes
before trusting it with your PC, but this repository cannot be cloned into a
copy of the application. Start with the [audit guide](docs/audit-guide.md).

## Safety and backup

| Safeguard | How it works |
| --- | --- |
| **Backup before change** | Original registry, policy, DNS, power-plan and startup values are saved before anything is modified, and every block has an undo path. The Automatic backup page lists each saved backup (date, size and type) and restores it from there with confirmation and full validation first. |
| **Nothing dangerous by default** | winposchet does not disable Windows Defender, the firewall or the Windows Update service, does not touch accessibility shortcuts or window animations, and never asks you to disable Smart App Control. |
| **Honest results** | Actions report success, partial success or failure as they actually happened — a block that applied some items and skipped others is reported as partial, never as total success or total failure; unreadable sensors show a dash; the Score explains its own formula. |
| **Administrator only when needed** | A single executable contains both modes: it opens in normal mode (NORMAL MODE badge), marks admin-only actions with a padlock, and reopens itself as administrator (ADMIN badge) only when you confirm. There is no installer and no separate admin download. |
| **Local by default** | No account, no login, no telemetry. Settings and backups live in `%AppData%\winposchet` on your own PC. |

### What it sees, accesses or changes

The full list is in [docs/what-it-changes.md](docs/what-it-changes.md), with
every command and registry key in [`commands/`](commands/). In short:

- **Registry and local group policies** (current user, and system with
  administrator): policies, privacy, Game Mode, background recording, GPU
  priority, mouse/keyboard, startup and cursors — always with a backup of the
  original values first.
- **Power plan**, keeping the previous plan to restore it.
- **Telemetry services and scheduled tasks**, only those in the blocks you
  choose.
- **Network**: DNS, Wi-Fi adapter properties and TCP parameters, only in the
  blocks you choose.
- **Temporary files and cache** during cleanup and maintenance, with
  confirmation before deleting.
- **Installed programs** through the official winget, only the ones you check.
- **Hardware sensors** read from Windows and the graphics driver; CPU
  temperature requires the optional PawnIO driver, installed by you from its
  official source.
- **Local Steam library** for the Library page; no login or password is ever
  requested.
- **Internet**: a discreet update check against this GitHub repository on
  opening, downloads you select, and ping/DNS measurement. No personal data
  is sent.

## Requirements and download

### Requirements

- Windows 10 or 11, 64-bit.
- Administrator rights only for the actions marked with a padlock; everything
  else runs in normal mode.
- .NET 8 Desktop Runtime **only for the Light edition** (see below). The
  Complete edition needs nothing installed.

### Light or Complete — which one should you download?

winposchet ships in two editions. **They are the same app**: same version,
same features, same screens, same commands and same settings. Nothing is
exclusive to one edition. The only difference is how .NET is provided, plus
the badge on the icon so you can tell them apart in Windows. Choose only one.

| | **winposchet Light** | **winposchet Complete** |
| --- | --- | --- |
| Download | `winposchet-light.exe` | `winposchet-complete.exe` |
| Size | About 15 MB | About 72 MB |
| .NET 8 Desktop | **Required** — must already be installed, or Windows asks you to install it before the app can open | **Not required** — everything the app needs is included inside the executable |
| Icon badge | Black badge with a cyan **L** | Black badge with a cyan **C** |
| Best for | PCs that already have .NET 8 Desktop and want the smallest file | Most people, and sharing with someone when you do not know what is installed on their PC |
| First launch | Opens right away | Can take a little longer while the included files are prepared |
| Updates | Only to new Light releases | Only to new Complete releases |

Both editions use the same settings and the same backups in
`%AppData%\winposchet`, and only one copy runs at a time, so keeping both
side by side brings no benefit. If you switch editions later, your settings
and backups are kept.

**How to tell them apart in Windows:** the file name, the black badge with a
cyan **L** or **C** on the icon (Explorer, search, taskbar, Alt+Tab and the
system tray), the `LIGHT` / `COMPLETE` label next to the version in the app
footer and Settings, the file properties ("winposchet Light" or
"winposchet Complete"), and the file size.

### Download

1. Download **one** edition — `winposchet-light.exe` or
   `winposchet-complete.exe` — from the
   [Releases page](https://github.com/bezerra17/winposchet/releases).
2. Run it from any folder — Downloads, Desktop, a pendrive. There is no
   installer and nothing to set up.
3. The app opens in normal mode. When an action needs administrator, it asks
   and reopens itself elevated; the badge next to the name always shows which
   mode is running.

> The executable is not code-signed yet, so SmartScreen may warn on first
> launch while the file builds reputation. Verify the SHA-256 published with
> each release, and do not disable Smart App Control because of this.

**SHA-256 of the current release (v2.1.15):**

| File | SHA-256 |
| --- | --- |
| `winposchet-light.exe` | `4769ffd970ddb7f128eb2ff1afa4147edebcd09b13b7f7e79b955931502142ca` |
| `winposchet-complete.exe` | `3c8edf96e1609164c62067bf315a00c47e12b902ca865e3726cca1ba4586387e` |

### Updates

On opening, winposchet discreetly checks this repository for a newer release.
When one exists, it offers the download, verifies the SHA-256 before
installing anything (and refuses the update if the digest or the file size
does not match), replaces the executable in place without leaving duplicates,
and rolls back automatically if the new version fails to start. Each edition
only ever updates to its own edition — Light never updates into Complete, and
Complete never updates into Light. Your settings in `%AppData%\winposchet`
are preserved across updates. See
[requirements and install](docs/requirements-and-install.md).

## Documentation

| Start here | Contents |
| --- | --- |
| [Documentation index](docs/README.md) | Map of everything below |
| [Audit guide](docs/audit-guide.md) | How to verify the app against this repository |
| [How it works](docs/how-it-works.md) | Architecture and execution model |
| [Main sections](docs/main-sections.md) | Every area of the app, page by page |

| Safety and transparency | Contents |
| --- | --- |
| [What it changes](docs/what-it-changes.md) | The complete list of changes per block |
| [Local and offline](docs/local-and-offline.md) | What runs offline and the few online moments |
| [Permissions](docs/permissions.md) | Normal mode vs administrator, no account, no telemetry |
| [Network and embedded tools](docs/network-and-embedded-tools.md) | Endpoints contacted and tools embedded in the app |
| [Group-policy backup and undo](docs/gpedit-undo.md) | How the gpedit backup is made and restored |

| Hardware and setup | Contents |
| --- | --- |
| [Reading Windows data](docs/reading-windows-data.md) | How sensors and system data are read |
| [Drivers](docs/drivers.md) | Driver pages and the optional PawnIO driver |
| [Requirements and install](docs/requirements-and-install.md) | System requirements, download and updates |
| [Credits and terms](docs/credits-and-terms.md) | Credits, optional donation and terms of use |

## Credits, donations and terms

winposchet is **100% free**, made by **bezerra17** with no intention of making
money. If you use it and want to say thanks, the Credits page in the app
invites Steam friend requests to
[esp33y](https://steamcommunity.com/id/esp33y/) — and offers a discreet,
entirely optional Bitcoin donation (any amount, even one dollar) via a QR code
generated in the app from the receiving address
`bc1qmyh3u7q3xzzlzaftpa0rhn60c0kt589u9mvs6f` (Bitcoin network only; crypto
transfers cannot be refunded). Donating unlocks nothing — every feature is
free for everyone.

### Credits

- Group-policy method based on the **1155 do ET** video.
- HUD inspired by **ResetExplode**, by GustavoReset (MIT), with its own
  implementation — see [`credits/`](credits/).

### Terms

Reverse engineering, decompiling, disassembling, or attempting to extract the
source code of winposchet is prohibited, except where applicable law
expressly permits it. This audit layer is the open part; the main code, layout
and original ideas stay closed. See
[docs/credits-and-terms.md](docs/credits-and-terms.md) and
[LICENSE.md](LICENSE.md).

---

<div align="center">

**winposchet** · by bezerra17 · 100% free

Independent project, not affiliated with Porsche AG or Microsoft.

</div>
