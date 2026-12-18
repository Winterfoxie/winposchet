# Main sections

## Optimization blocks
The Windows-changing scripts, grouped in blocks you check before applying:
group policies, games and system, privacy and taskbar, network and Wi-Fi,
mouse and keyboard, and cleanup. The block scripts are open in
[Blocks.cs](../Blocks.cs) and the [commands](../commands/) folder.

## Maintenance and tools
Program updates through winget, temporary-file and cache cleanup with
confirmation, system file and disk checks, timer resolution, network tools,
startup entries, drivers and cursors.

## Safety and undo
Automatic backup of original values before optimizing. The Automatic
backup page lists every saved backup with date, size and type —
optimization blocks, Windows Update, DNS, removed startup entries,
previous cursor scheme, original game tuning and dated driver backups
in Documents — and restores from there with confirmation, administrator
when the area requires it, and full validation before any value is
touched. Invalid backups are listed but never restored over anything.
Honest done/partial/failed logging, and undo restoring what was
saved; documented no-rollback items are declared in the log. Administrator actions show a lock before asking for elevation.
