# Audit guide

1. Start with [what-it-changes.md](what-it-changes.md) for the full surface.
2. Read [Blocks.cs](../Blocks.cs) for the exact optimization scripts.
3. Check [commands/](../commands/) for every external command and registry key.
4. Read [gpedit-undo.md](gpedit-undo.md) for backup and restore behavior.
5. Read [reading-windows-data.md](reading-windows-data.md) for every data source.

Nothing runs without the user checking a block and confirming. Administrator
actions are locked until elevation is approved.
