# Base architecture

winposchet is a single Windows desktop application (.NET 8, WPF),
distributed as one loose .exe per edition - Light
(`winposchet-light.exe`, requires .NET 8 Desktop installed) or
Complete (`winposchet-complete.exe`, .NET included, nothing to
install) - with no installer. Both editions are the same app; only
the packaging, the icon badge (cyan L/C), the edition label and the
update asset differ, and each edition only updates to its own
edition. The same file opens in normal mode and reopens itself as
administrator only when a system-changing action needs it; there is
no separate admin build.

- A normal-mode window that reads hardware and Windows state locally.
- An administrator gate: system-changing actions stay locked (padlock
  + explanation + "reopen as administrator") until elevation.
- A command layer that runs the open scripts in this repository, with
  backup of original values, honest logging (done / partial / failed)
  and undo.
- Ready power modes (Game, Balanced, Power saver, Silent) through
  powercfg, saving and restoring the previous plan. Presentation is a
  separate notification-silencing mode, not a power plan.
- A lightweight tray helper for quick modes and reopening as
  administrator, working from any folder the .exe sits in.
- Local settings in `%AppData%\winposchet`, remembered between
  sessions, written atomically.
- Languages: English (default), Portuguese and Spanish, across the
  whole app, tray and dialogs.
- No account, no login, no telemetry. The optimization core is local;
  internet is used only for the update check and for actions the user
  explicitly starts (winget, official pages, ping/DNS tests).

This repository is the half-open audit layer: the optimization block
scripts exactly as they run, plus this summarized functioning base.
The files in base/ are illustrative excerpts that summarize behaviour;
they are not the shipped application code and may be simpler than the
real implementation. The
interface, layout, main application code and original ideas built on
this base are not part of this repository and stay closed.
