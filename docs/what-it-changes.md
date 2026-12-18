# What winposchet sees, accesses or changes on Windows

## Sees (read-only)
- Processor name, load, cores and base clock.
- Graphics card, VRAM, temperature, load, clock and power from the driver.
- RAM, disk, network, startup programs and installed drivers.
- Local Steam game library, without login.
- Windows updates and winposchet updates on GitHub.

## Accesses
- Windows registry, current user and, with administrator, system.
- Local group policies, always with a backup first.
- Power plan, telemetry services and scheduled tasks in the chosen blocks.
- Network and Wi-Fi adapter in the network blocks.
- Internet only in the moments you start or approve: update check,
  checked downloads and installs, official pages, ping and DNS (see
  [network and embedded tools](network-and-embedded-tools.md)).

## Changes (only what you check)
- Windows privacy, telemetry, suggestions and ads.
- Game Mode, background recording, GPU priority and timer resolution.
- Mouse without acceleration, keyboard, USB and power settings.
- DNS and network parameters in the chosen blocks.
- Temporary files and cache, with confirmation.
- Programs through winget, only the checked ones.
- Cursors, startup entries and per-game profiles.

## Never touches
- Windows Defender, firewall and the Windows Update service.
- Accessibility shortcuts and window animations.
- Passwords, accounts or personal files.
