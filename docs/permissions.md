# Permissions

- One portable executable per edition (`winposchet-light.exe` or
  `winposchet-complete.exe`), no installer: normal and administrator
  modes live in the same file. It opens in normal mode (NORMAL MODE
  badge) and reopens itself as administrator (ADMIN badge) only after you
  confirm a locked action.
- Normal mode: reading hardware and Windows state, local settings, overlay.
- Administrator: optimization blocks, maintenance, undo, drivers backup
  and other system changes. Cursors install per user under
  `%AppData%\winposchet\cursors` plus the current-user registry, with no
  administrator needed. Locked actions show a lock before asking for
  elevation.
- No account, no login, no telemetry, no personal data collection.
