# Requirements and install

- Windows 10 or 11, 64-bit.
- Administrator only for the actions that change the system; the app opens
  in normal mode.
- .NET 8 Desktop Runtime only for the Light edition. The Complete edition
  includes everything it needs and requires no .NET installation.

## Light or Complete

Light and Complete are the same app: same version, same features, same
screens, same commands and same settings. Nothing is exclusive to one
edition. The only difference is how .NET is provided, plus the badge on
the icon so you can tell them apart in Windows. Choose only one.

| | winposchet Light | winposchet Complete |
| --- | --- | --- |
| Download | `winposchet-light.exe` | `winposchet-complete.exe` |
| Size | About 15 MB | About 70 MB |
| .NET 8 Desktop | Required — must already be installed, or Windows asks you to install it before the app can open | Not required — included inside the executable |
| Icon badge | Black badge with a cyan L | Black badge with a cyan C |
| Best for | PCs that already have .NET 8 Desktop and want the smallest file | Most people, and sharing when you do not know what is installed on the PC |
| Updates | Only to new Light releases | Only to new Complete releases |

v2.1.15 is currently in testing and is not published as a release yet;
the download available today is the latest published release. Download
one edition from
[Releases](https://github.com/bezerra17/winposchet/releases) and run it
from any folder. There is no installer and nothing is installed in the
background. Settings and backups live in `%AppData%\winposchet`, are shared
by both editions, and survive updates and edition switches: a new version
replaces the old file instead of installing a second copy, and only one
copy runs at a time.

How to tell them apart in Windows: the file name, the black badge with a
cyan L or C on the icon (Explorer, search, taskbar, Alt+Tab, system tray),
the LIGHT / COMPLETE label next to the version in the app footer and
Settings, the file properties ("winposchet Light" or
"winposchet Complete"), and the file size.

The executable is not code-signed yet, so SmartScreen may warn on first
launch. Verify the SHA-256 published with each release, and do not disable
Smart App Control because of this.

SHA-256 of the v2.1.15 test build (not yet published as a release), for
testers verifying the file they received:

- `winposchet-light.exe` (15,142,419 bytes):
  `2d10b91fb66a9ffc450af5d29a2420372f34f10dc432122ab6bbf0b8b39e01b4`
- `winposchet-complete.exe` (70,438,272 bytes):
  `283456040871be6df548626bc61a45916abd282cbdcbbca02ce91da6f4b0fd20`

When switching editions, exit the tray icon first and unpin the old
shortcut so Windows points at the new file; settings and backups are
shared and kept.
