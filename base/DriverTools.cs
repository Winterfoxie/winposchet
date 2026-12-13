// Driver tools: read the installed graphics driver, back up drivers with
// pnputil and open official manufacturer pages. Monitoring reads through
// the driver already installed; no new driver is installed for that.
using System.Diagnostics;
using Microsoft.Win32;

namespace winposchet;

public static class DriverTools
{
    public static string GraphicsDriverVersion()
    {
        using var key = Registry.LocalMachine.OpenSubKey(
            @"SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000");
        return key?.GetValue("DriverVersion")?.ToString() ?? "Unknown";
    }

    public static void BackupDrivers(string folder)
    {
        Directory.CreateDirectory(folder);
        Process.Start(new ProcessStartInfo("pnputil",
            $"/export-driver * \"{folder}\"")
        {
            UseShellExecute = false,
            CreateNoWindow = true
        })?.WaitForExit();
    }
}
