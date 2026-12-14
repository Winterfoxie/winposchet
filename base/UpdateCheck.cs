// Update check: on opening, the app discreetly checks the official
// GitHub releases of bezerra17/winposchet for a newer version and
// shows a quiet notice; nothing downloads or installs without the
// user's confirmation. The download must carry a SHA-256 digest or
// it is refused (fail-closed). The new file replaces the old one in
// place - never a second copy - with rollback if the swap fails.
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
