// Reading Windows data locally: processor, graphics card, memory and disk.
// Everything is read from Windows and the installed driver; nothing is sent.
using Microsoft.Win32;

namespace winposchet;

public static class HardwareReader
{
    public static string ProcessorName()
    {
        using var key = Registry.LocalMachine.OpenSubKey(
            @"HARDWARE\DESCRIPTION\System\CentralProcessor\0");
        return key?.GetValue("ProcessorNameString")?.ToString()?.Trim()
            ?? "Unknown processor";
    }

    public static int LogicalCores() => Environment.ProcessorCount;

    public static (long totalBytes, long freeBytes) SystemDrive()
    {
        var drive = new DriveInfo(Path.GetPathRoot(
            Environment.SystemDirectory) ?? "C:\\");
        return (drive.TotalSize, drive.AvailableFreeSpace);
    }
}
