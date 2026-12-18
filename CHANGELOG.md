# Changelog

## 2.1.15 (in testing, not yet published as a release)
- Two editions of the same app: **Light** (`winposchet-light.exe`, about
  15 MB, requires .NET 8 Desktop installed, cyan L badge on the icon) and
  **Complete** (`winposchet-complete.exe`, about 70 MB, no .NET
  installation required, cyan C badge). Same version, features, screens,
  commands and settings in both; only the packaging, the edition label
  and the update asset differ. Each edition only updates to its own
  edition, and settings/backups are shared and kept when switching.
- Broad audit of the PowerShell commands and system changes, with fixes:
  backups are validated before they are written and can no longer trap a
  block or undo; original values outside the expected range are preserved
  or skipped with a warning instead of failing the whole block; undo
  finishes cleanly when only documented no-rollback notes remain; a
  deleted previous power plan falls back safely; Game Mode saves and
  restores its original values; DNS, network reset and the optional
  PawnIO install ask for administrator up front and run under the same
  lock and logging as everything else; scheduled cleanup and Windows
  Update checks report their real result; the updater only accepts its
  own edition's asset (never a setup/installer file) and requires the
  published size and SHA-256; driver restore takes a dated snapshot of
  the current drivers first; cursor install/restore rolls back cleanly.
- Honest partial results: a block that applied some items and skipped
  others is reported as partial, with the full log kept.
- New interface options, same identity: responsive layout with an
  icon-only sidebar in narrow windows, a bottom log drawer, comfortable
  and compact density, a live header (mode, power plan, Score),
  constellation intensity with a reduce-motion option, expandable cards,
  live colour preview, and Ctrl+K quick search across every page.
- Includes the 2.1.14 fix for the Optimization page failing to open.
- Bug-fix round from a full inspection: Automatic backup no longer
  blocks itself, DNS and the pending game plan run under the common
  lock, adapter power fields are only changed when captured, the log
  drawer no longer duplicates lines, Ctrl+K traps focus, the tray
  helper hands over when the edition or version changes, the updater
  no longer confirms health on a fast close and recovers from an
  invalid marker, links open de-elevated, and the PDF report no longer
  includes the local IP address.

## 2.1.14
- Fixed the Optimization page failing to open ("Collection was
  modified" while building the page).

## 2.1.11
- AppData documents migrated to English without losing configuration
  or backups.

## 2.1.10
- Interface and stability fixes from the 2.1.x review rounds.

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
