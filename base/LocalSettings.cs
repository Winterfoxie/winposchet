// Local settings: stored in %AppData%\winposchet, remembered between
// sessions, written atomically so a crash never corrupts them.
namespace winposchet;

public static class LocalSettings
{
    public static string Folder => Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData),
        "winposchet");

    public static void Save(string name, string content)
    {
        Directory.CreateDirectory(Folder);
        string target = Path.Combine(Folder, name);
        string temp = target + ".tmp";
        File.WriteAllText(temp, content);
        File.Move(temp, target, overwrite: true);
    }

    public static string Load(string name)
    {
        string target = Path.Combine(Folder, name);
        return File.Exists(target) ? File.ReadAllText(target) : "";
    }
}
