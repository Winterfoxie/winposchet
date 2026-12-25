# Windows warning on first launch — expected

winposchet is a single self-contained `winposchet.exe`: no installer, no
zip, and nothing else to download. It is **not code-signed yet**, so the
first time you run it, Windows may warn you. This page explains what each
warning means, how to verify the file you downloaded, and what you should
never do about it.

> **v2.2.0 is currently in testing and is not published as a release
> yet.** When it is published, the only official download will be the
> [Releases page](https://github.com/Winterfoxie/winposchet/releases) of
> this repository. The SHA-256 published below is for the current v2.2.0
> test build, so testers can verify the file they received.

## The three different warnings

Windows has three separate mechanisms that people often mix up:

1. **SmartScreen — "Windows protected your PC".** This is a reputation
   warning, not a virus detection. SmartScreen warns about files it has
   not seen often enough yet. A brand-new, unsigned file starts with no
   reputation, so the warning appears even when the file is clean.
2. **Windows Defender quarantine.** Defender can flag a file as a trojan
   when its heuristics or machine-learning models think it looks
   suspicious. An optimizer that touches registry keys, services and
   power plans can look suspicious to those models even when everything
   it does is documented in this repository. That is a false positive,
   and Microsoft has an official review process for it (see below).
3. **Smart App Control.** On Windows 11, Smart App Control can block
   unsigned files that do not have positive reputation, sometimes without
   an easy "run anyway" option.

## What to do when SmartScreen warns

1. First, verify the file (next section). Only continue if the hash
   matches.
2. On the "Windows protected your PC" screen, click **More info**.
3. Click **Run anyway**.

That is all. The warning is expected for a new unsigned file, and it
fades as the exact same file accumulates clean downloads.

## Verify the file before running it

Every build's SHA-256 is published with it. For the current v2.2.0 test
build (not yet published as a release):

| File | Size (bytes) | SHA-256 |
| --- | --- | --- |
| `winposchet.exe` | 75,274,670 | `738c6363b74af5f285bf9062a34cf89e531c785c90bb65d369d4d8d65768e2d0` |

To check your copy, open PowerShell in the folder where you saved the
file and run:

```powershell
Get-FileHash .\winposchet.exe -Algorithm SHA256
```

Compare the result with the published hash. **If it differs, the file is
not the original — delete it and download it again from this
repository.** Do not run a file whose hash does not match, no matter who
sent it to you.

## What we do on our side

- **False-positive review before each release.** As part of the release
  process, each public release build is submitted to Microsoft for
  false-positive review before it is announced, so Windows Defender does
  not treat the app as a trojan. A submission clears that exact file; a
  later build that gets flagged is submitted again.
- **Published SHA-256 and size** for every build, so anyone can verify
  the file byte for byte before running it.
- **The warning explained up front**, here and in the README, so it is
  expected instead of frightening.
- **One stable file per release.** SmartScreen reputation belongs to the
  exact file. Keeping the same released file up lets clean downloads
  build that reputation until the warning disappears on its own;
  rebuilding frequently would reset it to zero every time, so we do not
  do that.

## What never to do

**Never disable Windows Defender, SmartScreen or Smart App Control for
any program — including winposchet.** Turning your protection off because
a program asked is exactly what malware wants. winposchet never asks for
that, does not disable Defender, the firewall or Windows Update, and
never asks you to disable Smart App Control. If a copy of winposchet (or
anyone claiming to share it) tells you to turn protection off, it is not
the real thing — delete it.

If Smart App Control blocks the file with no way to run it, the honest
options are to wait for a signed or Microsoft Store release, or to not
run it. We would rather lose a download than train anyone to switch
their protection off.
