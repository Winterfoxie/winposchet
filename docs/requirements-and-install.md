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
| Size | About 15 MB | About 72 MB |
| .NET 8 Desktop | Required — must already be installed, or Windows asks you to install it before the app can open | Not required — included inside the executable |
| Icon badge | Black badge with a cyan L | Black badge with a cyan C |
| Best for | PCs that already have .NET 8 Desktop and want the smallest file | Most people, and sharing when you do not know what is installed on the PC |
| Updates | Only to new Light releases | Only to new Complete releases |

Download one edition from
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

SHA-256 of the current release (v2.1.15):

- `winposchet-light.exe`:
  `4769ffd970ddb7f128eb2ff1afa4147edebcd09b13b7f7e79b955931502142ca`
- `winposchet-complete.exe`:
  `3c8edf96e1609164c62067bf315a00c47e12b902ca865e3726cca1ba4586387e`
