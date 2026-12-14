# Changelog

## 2.1.13
- Automatic backup page now lists every saved backup with date, size
  and type (optimization, Windows Update, DNS, startup, cursor, game
  tuning and dated driver backups) and restores from there, with
  confirmation, administrator when the area requires it, and full
  validation before any value is touched. Invalid backups are listed
  but never restored over anything.

## 2.1.12
- Restore point removed; automatic backup of original values and the
  backup folder remain.
- AppData files and settings keys in English, migrated without losing
  configuration or backups.
- Script execution fixed: the app no longer holds its own script open
  while PowerShell runs it.

## 2.1.9
- Single portable `winposchet.exe`: normal and administrator modes in one
  file, no installer. Opens in normal mode; locked actions offer to reopen
  as administrator.
- Credits page: 100% free statement, Steam friend invite
  (https://steamcommunity.com/id/esp33y/) with copyable link, and a discreet
  optional Bitcoin donation QR generated in-app.
- Terms prohibiting reverse engineering, decompilation and source
  extraction, except where applicable law expressly permits it.
- Silent and Presentation ready modes; scheduled weekly light cleanup.
- Dynamic PDF reports (full report and PC Score) generated locally from
  each machine's own hardware, in the app language and colour.
- Discreet GitHub update check on opening, with SHA-256 verification and
  rollback; the new version replaces the old file, never duplicates it.
- Languages: English (default), Português and Español throughout the app,
  tray and dialogs. Russian was removed.
- Sidebar navigation rebuilt as plain buttons; group headers only
  expand/collapse and never navigate.
- Winged-fox identity across the app, taskbar, tray and PDF reports.

## 2.1.0
- Game, Balanced and Power saver ready modes.
- PC Score with crown, Apps group, Processor and Graphics card pages.
- ADMIN / NORMAL MODE badge, lock and administrator prompt.
- Integrated tray menu and settings that are truly remembered.
- Full bug reviews with a detailed report.
