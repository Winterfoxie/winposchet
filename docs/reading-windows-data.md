# How the app reads Windows data

- **Processor**: name, cores and base clock from the Windows registry; load from system times.
- **Graphics card**: name and driver from the registry; temperature, load, clock, power and VRAM through the installed driver (NVML on NVIDIA).
- **Memory and disk**: total/used RAM and free space from Windows APIs.
- **Network**: adapter, ping and DNS measurement; nothing is sent with personal data.
- **Startup and drivers**: registry Run keys, StartupApproved state and the installed-driver list.
- **Games**: the local Steam library folders on disk. No login, no password, no account access.
- **Settings and state**: current Windows values are read before any change, so backups hold the real originals.

All reading is local. The only internet use is update checks, downloads you
select, and ping/DNS measurement.
