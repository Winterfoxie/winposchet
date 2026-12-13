// Command layer: runs the open scripts from this repository, captures the
// result honestly (done / partial / failed) and never reports false success.
using System.Diagnostics;

namespace winposchet;

public static class CommandRunner
{
    public static async Task<int> RunPowerShellAsync(string script)
    {
        string file = Path.Combine(Path.GetTempPath(),
            $"winposchet-{Guid.NewGuid():N}.ps1");
        await File.WriteAllTextAsync(file, script);
        try
        {
            var psi = new ProcessStartInfo("powershell",
                $"-NoProfile -ExecutionPolicy Bypass -File \"{file}\"")
            {
                UseShellExecute = false,
                CreateNoWindow = true,
                RedirectStandardOutput = true,
                RedirectStandardError = true
            };
            using var process = Process.Start(psi)!;
            string output = await process.StandardOutput.ReadToEndAsync();
            string error = await process.StandardError.ReadToEndAsync();
            await process.WaitForExitAsync();
            Console.Write(output);
            Console.Error.Write(error);
            return process.ExitCode;
        }
        finally { try { File.Delete(file); } catch { } }
    }
}
