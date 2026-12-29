using System;
using System.Diagnostics;
using System.IO;
using System.Windows.Forms;

namespace AnymeZFullUninstaller
{
    internal static class Program
    {
        [STAThread]
        private static int Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);

            string appDir = AppDomain.CurrentDomain.BaseDirectory;
            string uninstallerPath = Path.Combine(appDir, "unins000.exe");

            if (!File.Exists(uninstallerPath))
            {
                MessageBox.Show(
                    "Could not find unins000.exe in:\n" + appDir +
                    "\n\nPlease uninstall AnymeZ from Windows Settings > Apps.",
                    "Uninstall AnymeZ (Full Clean)",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Error
                );
                return 1;
            }

            string docsDir = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments),
                "AnymeZ"
            );
            string appDataDir = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData),
                "com.example",
                "AnymeZ"
            );
            string localWebViewDir = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                "anymez.exe.WebView2"
            );

            string prompt =
                "This will completely uninstall AnymeZ AND permanently delete ALL AnymeZ data:\n\n" +
                "- App folder: " + appDir.TrimEnd('\\') + "\n" +
                "- User data (database, settings, extensions, shaders, clips, downloads, mpv.conf):\n  " + docsDir + "\n" +
                "- App support & caches:\n  " + appDataDir + "\n" +
                "- WebView2 cache:\n  " + localWebViewDir + "\n\n" +
                "This cannot be undone. Continue?\n" +
                "(To keep your data, cancel and run normal Uninstall AnymeZ instead.)";

            DialogResult choice = MessageBox.Show(
                prompt,
                "Uninstall AnymeZ (Full Clean)",
                MessageBoxButtons.YesNo,
                MessageBoxIcon.Warning,
                MessageBoxDefaultButton.Button2
            );

            if (choice != DialogResult.Yes)
            {
                return 0;
            }

            try
            {
                var startInfo = new ProcessStartInfo
                {
                    FileName = uninstallerPath,
                    Arguments = "/CLEAN=1 /SILENT",
                    WorkingDirectory = Path.GetTempPath(),
                    UseShellExecute = true
                };
                Process.Start(startInfo);
                return 0;
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    "Failed to launch uninstaller:\n" + ex.Message,
                    "Uninstall AnymeZ (Full Clean)",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Error
                );
                return 1;
            }
        }
    }
}
