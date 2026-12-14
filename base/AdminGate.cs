// Administrator gate: one single .exe, no installer and no separate
// admin build. It opens in normal mode (asInvoker manifest) with a
// NORMAL MODE badge; system-changing actions show a padlock, stay
// dimmed and offer "reopen as administrator" instead of erroring.
// The elevated copy is the same file, from whatever folder it is in.
using System.Diagnostics;
using System.Security.Principal;

namespace winposchet;

public static class AdminGate
{
    public static bool IsAdministrator()
    {
        using var identity = WindowsIdentity.GetCurrent();
        return new WindowsPrincipal(identity)
            .IsInRole(WindowsBuiltInRole.Administrator);
    }

    // Reopens the same executable, from whatever folder it lives in,
    // asking Windows for elevation. Returns false if the user cancels.
    public static bool ReopenAsAdministrator(string extraArgs = "")
    {
        try
        {
            string exe = Environment.ProcessPath ?? "";
            Process.Start(new ProcessStartInfo(exe, extraArgs)
            {
                UseShellExecute = true,
                Verb = "runas",
                WorkingDirectory = Path.GetDirectoryName(exe) ?? ""
            });
            return true;
        }
        catch { return false; }
    }
}
