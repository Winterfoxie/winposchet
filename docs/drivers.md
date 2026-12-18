# How the drivers part works

- Reads the installed graphics driver version and date from Windows.
- Reads GPU temperature, load, clock, power and VRAM through the driver already installed on the PC (NVML on NVIDIA). No new driver is installed for monitoring.
- Lists installed drivers and can back them up with `pnputil` to your Documents folder.
- Can search Windows Update for certified drivers and open the manufacturer's official page.
- CPU temperature requires the optional PawnIO driver. The app can
  install it for you through winget (`namazso.PawnIO`) only when you
  click to install it, or you can install it yourself from its official
  source. Without it, the app shows no CPU temperature instead of
  guessing.
- The manufacturer-support button opens the official support page for
  known manufacturers. For an unknown manufacturer it opens a Google
  search for the manufacturer and motherboard model, and the button is
  labelled as a Google search so you know what is sent.
