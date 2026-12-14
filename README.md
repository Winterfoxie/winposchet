# winposchet

A free Windows optimizer by **bezerra17**. Independent project, not affiliated with Porsche AG or Microsoft.

This repository is the **audit layer** of winposchet: every command it runs and everything it changes on Windows, open for inspection. The interface, layout and original ideas of the application are not part of this repository.

## Screenshots

Real screenshots from the application and from the PDF reports it generates
locally. Hardware values, colours and language follow the PC and the settings
of the person using it; nothing in these images is hardcoded for one machine.

### Overview

![winposchet overview](docs/screenshots/overview.svg)

The home screen: a live CPU-load graph (1, 5 or 15 minutes), a Windows
Update check straight from Microsoft, and a component table with processor,
graphics card, RAM and drive — temperature, load, clock and power/usage read
from Windows and the graphics driver, with an honest dash where a sensor
cannot be read safely (CPU temperature needs the optional PawnIO driver).
Below, the memory-and-disk donut, recent events, PC Health with the PC Score
and the one-click ready modes (Game, Balanced, Power saver and more). The
sidebar groups every area: optimization blocks, maintenance and tools,
security and undo, PC Score, games, extras and trust (backup, statistics,
settings and credits).

### Settings

![winposchet settings](docs/screenshots/settings.svg)

Language and interface colour, your way: English (default), Português and
Español across the whole app, a colour palette that recolours the chart, logo,
borders and constellations together, an optional coloured border, and a
corner image — none, Kurumi, or an image of your own uploaded in Settings
(only one at a time, removable back to none). Settings are remembered when
the app closes and reopens, and the update check against this repository is
one click away.

### Bottleneck detector

![winposchet bottleneck detector](docs/screenshots/bottleneck-detector.svg)

What is holding performance back right now — CPU, GPU, RAM, temperature or
the monitor. It measures the real sensors for 5 seconds (CPU load and busiest
core, GPU load, temperature and VRAM, RAM, and, with the overlay on in a
game, FPS, frametime and 1% low), gives a ranked verdict with a suggestion,
and says plainly when something could not be measured instead of guessing.
The same page holds the safe stress test (short, limited CPU stress with a
stop button and automatic stop), a light RAM test and the monitor test, with
everything written to the log.

### PC Score report (PDF)

![winposchet PC Score report](docs/screenshots/pc-score-report.svg)

The short PDF report, generated 100% locally: the PC Score out of 100 with
the white crown, the exact formula behind it, how many points were earned and
how many are left, and — item by item on the next page — what is already
right on that PC and what is missing. The accent colour follows the colour
chosen in Settings.

### Full PC report (PDF)

![winposchet full PC report](docs/screenshots/full-pc-report.svg)

The complete PDF report: the whole PC, not just the score. Full hardware,
sensors and health, applied tweaks and where the Score came from, backup and
the undo path, and a benchmark (CPU, memory, disk and ping) measured on that
machine with the method stated — read from the PC at generation time, with a
dash for anything that cannot be read safely, never invented.

## Documentation

Full documentation lives in [docs/](docs/README.md): how it works, the main
sections, every optimization block, what it changes, how it reads Windows
data, drivers, and the group-policy backup and undo.

## Requirements

Windows 10 or 11, 64-bit. Download `winposchet.exe` from Releases and run it
from any folder — no installer. See
[requirements and install](docs/requirements-and-install.md).

## 100% local core

Optimization, modes, monitoring, overlay, backup and undo run entirely on
your PC, with no internet connection needed and nothing sent anywhere.
A discreet update check runs against this GitHub repository when the app
opens; downloads you select and ping/DNS measurement happen only when you ask. See [local and offline](docs/local-and-offline.md).

## What it does

- Optimization blocks: group policies, privacy and telemetry, services, power, network and Wi-Fi, mouse and keyboard, gaming and GPU.
- Ready modes — Game, Balanced, Power saver, Silent and Presentation — switching the whole PC profile in one click, with the previous plan restored.
- Maintenance: program updates, temporary-file and cache cleanup, system and disk checks.
- Monitoring: CPU/GPU load and temperature, memory, disk, network and a PC Score.
- In-game overlay with FPS, frametime and hardware usage.
- Game library with per-game profiles, Windows startup, drivers and cursors.
- Backup before optimizing, with a full undo option.
- Interface in English (default), Português and Español, with settings remembered.

## What it sees, accesses or changes

See [docs/what-it-changes.md](docs/what-it-changes.md) for the full list, and the
[commands](commands/) folder for every command and registry key used.

- **Registry** (current user and, with administrator, system): policies, privacy, Game Mode, background recording, GPU priority, mouse/keyboard, startup and cursors.
- **Local group policies**, always with a backup of the original values first.
- **Power plan**, keeping the previous plan to restore it.
- **Telemetry services and scheduled tasks**, only those in the blocks you choose.
- **Network**: DNS, Wi-Fi adapter properties and TCP parameters, only in the blocks you choose.
- **Temporary files and cache** during cleanup and maintenance, with confirmation before deleting.
- **Installed programs** through winget, only the ones you check.
- **Hardware sensors** read from Windows and the graphics driver; CPU temperature requires the optional PawnIO driver, installed by you.
- **Local Steam library** for the Library page; no login or password is ever requested.
- **Internet**: a discreet update check against this GitHub repository on opening, downloads you check, and ping/DNS measurement. No personal data is sent.
- **Administrator**: a single `winposchet.exe` contains both modes — it opens in normal mode (NORMAL MODE badge) and reopens itself as administrator (ADMIN badge) only when you confirm a locked action. There is no installer and no separate admin download.

It does not disable Windows Defender, the firewall or Windows Update, and it does not touch accessibility shortcuts or window animations.

## Credits

- Group-policy method based on the 1155 do ET video.
- HUD inspired by ResetExplode, by GustavoReset (MIT), with its own implementation.

## Credits, donations and terms

winposchet is 100% free, made by bezerra17 with no intention of making
money. The Credits page in the app invites Steam friend requests to
[esp33y](https://steamcommunity.com/id/esp33y/) and offers a discreet,
optional Bitcoin donation (any amount, even one dollar) via a QR code
generated in the app from the receiving address
`bc1qmyh3u7q3xzzlzaftpa0rhn60c0kt589u9mvs6f` (Bitcoin network only;
crypto transfers cannot be refunded). Donating is entirely optional and
unlocks nothing.

Reverse engineering, decompiling, disassembling, or attempting to extract
the source code of winposchet is prohibited, except where applicable law
expressly permits it. This audit layer is the open part; the main code,
layout and original ideas stay closed. See
[docs/credits-and-terms.md](docs/credits-and-terms.md).
