# How winposchet works

1. It opens in normal mode and reads your hardware, Windows settings and current state.
2. You choose what to apply. Nothing changes on its own.
3. Before changing system settings, it saves a backup of the original values.
4. Actions that need administrator show a lock first and ask for elevation.
5. Every applied block is logged honestly: done, partial or failed.
6. Undo restores the saved original values.

Settings are stored locally in `%AppData%\winposchet`. No account, no login, no personal data sent anywhere.
