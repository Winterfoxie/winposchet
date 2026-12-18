# Local core, explicit network moments

The optimization core of winposchet runs locally on your PC. Applying
blocks, modes, monitoring, overlay, backup and undo need no internet
connection.

Internet use is limited to moments you start or approve:

- A discreet update check against the official GitHub repository when
  the app opens (version comparison only, warning in the footer;
  downloading and replacing the executable requires your click,
  confirmation and SHA-256 verification).
- Installing or updating programs you check, through winget — including
  the optional PawnIO driver, only on your explicit click.
- Windows Update and Defender definition updates during maintenance or
  update checks you start.
- Measuring ping and DNS, including a fixed ping target (1.1.1.1)
  labelled in the app.
- Opening official driver, manufacturer or repository pages, including
  a Google search fallback for unknown manufacturers, labelled in the
  app.

With the network cable unplugged, the local optimization still works;
the online moments above simply report that they could not run.
