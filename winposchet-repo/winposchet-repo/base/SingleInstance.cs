// Single instance: a second launch focuses the existing window instead of
// opening another copy fighting over the same settings and files.
namespace winposchet;

public static class SingleInstance
{
    private static Mutex? _mutex;

    public static bool TryAcquire()
    {
        _mutex = new Mutex(true, "winposchet-main", out bool created);
        return created;
    }
}
