# Project base

- Platform: Windows 10/11, 64-bit
- Runtime: .NET 8 Desktop
- UI framework: WPF
- Distribution: single `winposchet.exe`, no installer, runs from any folder
- Elevation: `asInvoker` manifest; elevation is requested only for
  system-changing actions
- Data: local settings and backups in `%AppData%\winposchet`
