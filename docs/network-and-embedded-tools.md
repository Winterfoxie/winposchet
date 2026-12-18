# Network endpoints and embedded tools

## Network endpoints (only in the moments you start or approve)
- `api.github.com` — winposchet update check; the download itself comes
  from `github.com` release assets (which redirect to GitHub's download
  storage) only after you click the update notice and confirm.
- winget sources — installing or updating programs you check, including
  the optional PawnIO driver (`namazso.PawnIO`) on your explicit click.
- Windows Update and Defender definition updates, during maintenance
  or update checks you start.
- Ping/DNS measurement: targets you choose, plus a fixed ping target
  (1.1.1.1, Cloudflare) labelled in the app and used by the benchmark
  and network page.
- Official manufacturer and repository pages you open (NVIDIA, AMD,
  Intel, Dell, ASUS, MSI, Gigabyte, HP, Lenovo, GitHub, Steam, YouTube),
  plus a Google search fallback for unknown manufacturers that sends
  the manufacturer and motherboard model as the query; the button is
  labelled as a Google search.
- DNS servers you apply from the DNS page (for example Cloudflare or
  Google DNS) become your adapter's DNS only when you apply them.

The optimization core needs no network at all.

## Embedded tools
- Timer Resolution and TCPOptimizer are integrated for the tools pages,
  hash-checked and extracted locally on first use. They belong to their
  respective authors.
- The AltSnap installer is embedded for the AltSnap page, hash-checked
  before it opens. AltSnap is by RamonUnch.
- Vision Cursor Black and White packs are embedded for the cursors page.
- PawnIO is optional: the app can install it through winget
  (`namazso.PawnIO`) only on your explicit click, or you can install it
  yourself from its official source.
