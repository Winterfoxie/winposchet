// Application entry: single instance, tray-helper mode and a global error
// handler that saves details locally instead of closing in silence.
using System.Windows;

namespace winposchet;

public partial class App : Application
{
    protected override void OnStartup(StartupEventArgs e)
    {
        if (e.Args.Contains("--ajudante"))
        {
            TrayHelper.OpenAsAdministrator();
            Shutdown();
            return;
        }
        if (!SingleInstance.TryAcquire())
        {
            Shutdown();
            return;
        }
        base.OnStartup(e);
    }
}
