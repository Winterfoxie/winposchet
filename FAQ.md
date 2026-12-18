# FAQ

**Light or Complete — what is the difference?** They are the same app:
same version, same features, same screens, same commands and same
settings. Light (`winposchet-light.exe`, about 15 MB, cyan L badge on the
icon) requires .NET 8 Desktop already installed. Complete
(`winposchet-complete.exe`, about 70 MB, cyan C badge) includes
everything it needs and opens on Windows 10/11 64-bit with no .NET
installation. Choose only one; if you are not sure whether .NET is
installed, take Complete. Both share the same settings and backups, and
switching editions later keeps them. When switching, exit the tray icon
first and unpin the old shortcut so Windows points at the new file.

**Does it need administrator?** It opens in normal mode. System changes show a
lock and ask for elevation only when needed.

**Can I undo everything?** Most things, not literally everything.
Original values are backed up before applying where a backup is
possible, and undo restores them. A few documented items have no
automatic rollback (for example a value that was never captured, or
Windows Update being left automatic instead of restoring a disabled
state); those are declared in the log when they happen.

**Does it send my data anywhere?** There is no account, login or
telemetry. Internet is used only for the update check, downloads and
installs you select, official pages you open, and ping/DNS measurement
(including a fixed ping target, 1.1.1.1, labelled in the app).

**Is v2.1.15 available for download?** Not yet — v2.1.15 is in testing.
The Releases page has the latest published release; the README lists the
v2.1.15 test-build hashes for testers.

**Is it affiliated with Porsche or Microsoft?** No. Independent project.
