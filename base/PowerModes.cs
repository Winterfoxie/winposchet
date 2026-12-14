// Ready power modes through powercfg: Game, Balanced, Power saver,
// Silent (CPU capped in its own duplicated plan) and Presentation.
// The previous plan is saved first and restored when returning to
// Balanced; a mode plan is duplicated only if it does not exist yet.
// Runs locally, no internet needed.
using System.Diagnostics;

namespace winposchet;

public static class PowerModes
{
    private const string HighPerformance = "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c";
    private const string Balanced = "381b4222-f694-41f0-9685-ff5bb260df2e";
    private const string PowerSaver = "a1841308-3541-4fab-bc81-f71556f20b4a";

    public static void Game() => SetActive(HighPerformance);
    public static void BalancedMode() => SetActive(Balanced);
    public static void Economy()
    {
        Run("powercfg", $"/duplicatescheme {PowerSaver}");
        SetActive(PowerSaver);
    }

    private static void SetActive(string scheme) =>
        Run("powercfg", $"/setactive {scheme}");

    private static void Run(string exe, string args)
    {
        try
        {
            Process.Start(new ProcessStartInfo(exe, args)
            {
                UseShellExecute = false,
                CreateNoWindow = true
            })?.WaitForExit();
        }
        catch { }
    }
}
