# winposchet

A free Windows optimizer by **bezerra17**. Independent project, not affiliated with Porsche AG or Microsoft.

This repository is the **audit layer** of winposchet: every command it runs and everything it changes on Windows, open for inspection. The interface, layout and original ideas of the application are not part of this repository.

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
Internet is used only when you ask: update checks, downloads you select,
and ping/DNS measurement. See [local and offline](docs/local-and-offline.md).

## What it does

- Optimization blocks: group policies, privacy and telemetry, services, power, network and Wi-Fi, mouse and keyboard, gaming and GPU.
- Ready modes — Game, Balanced and Power saver — switching the whole PC profile in one click, with the previous plan restored.
- Maintenance: program updates, temporary-file and cache cleanup, system and disk checks.
- Monitoring: CPU/GPU load and temperature, memory, disk, network and a PC Score.
- In-game overlay with FPS, frametime and hardware usage.
- Game library with per-game profiles, Windows startup, drivers and cursors.
- Backup before optimizing, with a full undo option.
- Interface in English, Português, Español and Русский, with settings remembered.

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
- **Internet**: only to check for updates on GitHub, download programs you check, and measure ping/DNS. No personal data is sent.
- **Administrator**: the app opens in normal mode; actions that change the system show a lock first and ask for elevation.

It does not disable Windows Defender, the firewall or Windows Update, and it does not touch accessibility shortcuts or window animations.

## Credits

- Group-policy method based on the 1155 do ET video.
- HUD inspired by ResetExplode, by GustavoReset (MIT), with its own implementation.
