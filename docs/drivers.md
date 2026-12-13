# How the drivers part works

- Reads the installed graphics driver version and date from Windows.
- Reads GPU temperature, load, clock, power and VRAM through the driver already installed on the PC (NVML on NVIDIA). No new driver is installed for monitoring.
- Lists installed drivers and can back them up with `pnputil` to your Documents folder.
- Can search Windows Update for certified drivers and open the manufacturer's official page.
- CPU temperature requires the optional PawnIO driver, installed by you from its official source. Without it, the app shows no CPU temperature instead of guessing.
