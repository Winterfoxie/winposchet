# Group-policy backup and undo

Before applying the group-policy block, winposchet saves every original value
to `%AppData%\winposchet\backup-gpedit.json`. Reapplying never overwrites that
original backup.

Undo reads the backup, validates it, and restores each original value —
removing values that did not exist before. If validation fails, nothing is
changed and the failure is reported honestly.
