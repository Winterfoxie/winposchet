// Update check: the only routine internet use, and only when the user asks.
// Compares the installed version with the latest GitHub release numerically
// and never installs anything without confirmation. A new version replaces
// the old file; it never installs a second copy.
using System.Net.Http;
using System.Text.Json;

namespace winposchet;

public static class UpdateCheck
{
    public static async Task<Version?> LatestReleaseAsync()
    {
        using var http = new HttpClient();
        http.DefaultRequestHeaders.UserAgent.ParseAdd("winposchet");
        string json = await http.GetStringAsync(
            "https://api.github.com/repos/bezerra17/winposchet/releases/latest");
        using var doc = JsonDocument.Parse(json);
        string tag = doc.RootElement.GetProperty("tag_name").GetString() ?? "";
        return Version.TryParse(tag.TrimStart('v'), out var version)
            ? version : null;
    }
}
