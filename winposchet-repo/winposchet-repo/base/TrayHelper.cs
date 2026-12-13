// Tray helper: a lightweight companion that lives in the Windows tray,
// switches power modes and reopens the app as administrator on click.
// It asks for no elevation by itself and works from any folder.
using System.Diagnostics;

namespace winposchet;

public static class TrayHelper
{
    public static void OpenAsAdministrator()
    {
        string exe = Environment.ProcessPath ?? "";
        try
        {
            Process.Start(new ProcessStartInfo(exe)
            {
                UseShellExecute = true,
                Verb = "runas",
                WorkingDirectory = Path.GetDirectoryName(exe) ?? ""
            });
        }
        catch { }
    }
}
