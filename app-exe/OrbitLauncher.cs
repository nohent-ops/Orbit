// Orbit.exe - startet Orbit (Orbit.ps1 aus dem Programmordner) ohne Konsolenfenster.
// Gebaut auf GitHub (Windows) mit dem csc.exe des .NET Framework 4, siehe .github/workflows/orbit-exe.yml.
// Argument "min" (wie beim Autostart): Orbit minimiert oeffnen.
using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

[assembly: AssemblyTitle("Orbit")]
[assembly: AssemblyProduct("Orbit")]
[assembly: AssemblyDescription("Orbit - Gaming-Zentrale fuer Windows")]
[assembly: AssemblyVersion("3.7.0.0")]
[assembly: AssemblyFileVersion("3.7.0.0")]

static class OrbitLauncher
{
    [STAThread]
    static int Main(string[] args)
    {
        string dir = AppDomain.CurrentDomain.BaseDirectory;
        string ps1 = Path.Combine(dir, "Orbit.ps1");
        if (!File.Exists(ps1))
        {
            MessageBox.Show("Orbit.ps1 fehlt im Programmordner:\n" + dir + "\n\nBitte Orbit neu installieren.", "Orbit", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
        string psExe = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.System), @"WindowsPowerShell\v1.0\powershell.exe");
        if (!File.Exists(psExe)) psExe = "powershell.exe";

        string extra = "";
        foreach (string a in args)
        {
            string t = a.Trim().TrimStart('-', '/').ToLowerInvariant();
            if (t == "min") extra = " -Mode min";
        }

        var si = new ProcessStartInfo(psExe, "-STA -WindowStyle Hidden -NoProfile -ExecutionPolicy Bypass -File \"" + ps1 + "\"" + extra);
        si.WorkingDirectory = dir;
        si.UseShellExecute = false;
        si.CreateNoWindow = true;
        try { Process.Start(si); }
        catch (Exception e)
        {
            MessageBox.Show("Orbit konnte nicht starten:\n" + e.Message, "Orbit", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
        return 0;
    }
}
