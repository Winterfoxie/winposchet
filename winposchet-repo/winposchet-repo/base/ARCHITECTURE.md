# Base architecture

winposchet is a single Windows desktop application (.NET 8, WPF) with:

- A normal-mode window that reads hardware and Windows state locally.
- An administrator gate: system-changing actions stay locked until elevation.
- A command layer that runs the open scripts in this repository, with backup,
  honest logging and undo.
- A lightweight tray helper for quick modes and reopening as administrator.
- Local settings in `%AppData%\winposchet`, remembered between sessions.
- No account, no login, no telemetry. The optimization core is 100% local.

The interface, layout and original ideas built on this base are not part of
this repository.
