// Backup store: original values are saved before optimizing and never
// overwritten by reapplying. Undo restores exactly what was saved.
using System.Text.Json;

namespace winposchet;

public static class BackupStore
{
    public record Entry(string Path, string Name, bool Existed, long? Previous);

    public static void SaveOnce(string file, List<Entry> entries)
    {
        string target = Path.Combine(LocalSettings.Folder, file);
        if (File.Exists(target)) return; // keep the true original
        LocalSettings.Save(file, JsonSerializer.Serialize(entries));
    }

    public static List<Entry> Load(string file) =>
        JsonSerializer.Deserialize<List<Entry>>(LocalSettings.Load(file))
        ?? new List<Entry>();
}
