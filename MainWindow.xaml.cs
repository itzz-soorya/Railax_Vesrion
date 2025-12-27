using System;
using System.Diagnostics;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media.Imaging;
using UserModule.Services;

namespace UserModule
{
    public partial class MainWindow : Window
    {
        private readonly UpdateService _updateService;

        public MainWindow()
        {
            InitializeComponent();

            // Set icon in code to avoid pack URI issues in single-file deployment
            try
            {
                var iconPath = System.IO.Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "assests", "app.ico");
                if (System.IO.File.Exists(iconPath))
                {
                    this.Icon = new BitmapImage(new Uri(iconPath, UriKind.Absolute));
                }
            }
            catch { /* Icon is optional */ }

            // Initialize update service
            _updateService = new UpdateService("itzz-soorya", "Railax_Vesrion");

            // Load Login first
            var loginControl = new Login();
            loginControl.LoginSuccess += OnLoginSuccess;
            MainContent.Content = loginControl;

            // Check for updates on startup (silent check)
            CheckForUpdatesOnStartup();
        }

        // ✅ Use this to load UserControls inside MainContent
        public void LoadContent(UserControl content)
        {
            MainContent.Content = content;
        }

        // Called when login succeeds
        private void OnLoginSuccess(string username)
        {
            // Replace MainContent with Header after login
            var header = new Header();
            MainContent.Content = header;

            // Set the username in Header and load dashboard
            header.SetLoggedInUser(username);
            header.MainContentHost.Content = new Dashboard();
        }

        /// <summary>
        /// Checks for updates silently on application startup
        /// </summary>
        private async void CheckForUpdatesOnStartup()
        {
            try
            {
                var updateAvailable = await _updateService.CheckForUpdatesAsync();
                
                if (updateAvailable)
                {
                    var result = MessageBox.Show(
                        $"A new version of Railax is available!\n\n" +
                        $"Current version: {_updateService.CurrentVersion}\n" +
                        $"Latest version: {_updateService.LatestVersion}\n\n" +
                        $"Release Notes:\n{_updateService.ReleaseNotes}\n\n" +
                        "Would you like to download and install the update now?",
                        "Update Available - Railax",
                        MessageBoxButton.YesNo,
                        MessageBoxImage.Information);

                    if (result == MessageBoxResult.Yes)
                    {
                        await DownloadAndInstallUpdate();
                    }
                }
            }
            catch (Exception ex)
            {
                // Silent fail - don't interrupt user if update check fails
                System.Diagnostics.Debug.WriteLine($"Auto-update check failed: {ex.Message}");
            }
        }

        /// <summary>
        /// Downloads and installs the update
        /// </summary>
        private async Task DownloadAndInstallUpdate()
        {
            try
            {
                var progressDialog = new Window
                {
                    Title = "Downloading Update",
                    Width = 400,
                    Height = 150,
                    WindowStartupLocation = WindowStartupLocation.CenterScreen,
                    ResizeMode = ResizeMode.NoResize,
                    WindowStyle = WindowStyle.ToolWindow,
                    Owner = this
                };

                var stackPanel = new StackPanel { Margin = new Thickness(20) };
                var statusText = new TextBlock 
                { 
                    Text = "Downloading update...",
                    FontSize = 14,
                    Margin = new Thickness(0, 0, 0, 10)
                };
                var progressBar = new System.Windows.Controls.ProgressBar
                {
                    Height = 25,
                    Minimum = 0,
                    Maximum = 100
                };

                stackPanel.Children.Add(statusText);
                stackPanel.Children.Add(progressBar);
                progressDialog.Content = stackPanel;

                progressDialog.Show();

                var progress = new Progress<int>(percent =>
                {
                    progressBar.Value = percent;
                    statusText.Text = $"Downloading update... {percent}%";
                });

                var downloadPath = await _updateService.DownloadUpdateAsync(progress);
                
                progressDialog.Close();

                var installResult = MessageBox.Show(
                    $"Update downloaded successfully!\n\n" +
                    $"The installer has been saved to:\n{downloadPath}\n\n" +
                    "The application will now close and launch the installer.\n" +
                    "Click OK to continue.",
                    "Update Ready - Railax",
                    MessageBoxButton.OK,
                    MessageBoxImage.Information);

                // Launch installer
                Process.Start(new ProcessStartInfo
                {
                    FileName = downloadPath,
                    UseShellExecute = true
                });

                // Close application
                Application.Current.Shutdown();
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    $"Error downloading update:\n\n{ex.Message}\n\n" +
                    "Please try again later or download manually from GitHub.",
                    "Update Error - Railax",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);
            }
        }

        /// <summary>
        /// Public method to manually check for updates
        /// Can be called from menu or button
        /// </summary>
        public async void CheckForUpdatesManually()
        {
            try
            {
                var updateAvailable = await _updateService.CheckForUpdatesAsync();
                
                if (updateAvailable)
                {
                    var result = MessageBox.Show(
                        $"A new version is available!\n\n" +
                        $"Current version: {_updateService.CurrentVersion}\n" +
                        $"Latest version: {_updateService.LatestVersion}\n\n" +
                        $"Release Notes:\n{_updateService.ReleaseNotes}\n\n" +
                        "Would you like to download and install the update now?",
                        "Update Available - Railax",
                        MessageBoxButton.YesNo,
                        MessageBoxImage.Information);

                    if (result == MessageBoxResult.Yes)
                    {
                        await DownloadAndInstallUpdate();
                    }
                }
                else
                {
                    MessageBox.Show(
                        $"You are already using the latest version!\n\n" +
                        $"Current version: {_updateService.CurrentVersion}",
                        "No Updates Available - Railax",
                        MessageBoxButton.OK,
                        MessageBoxImage.Information);
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    $"Error checking for updates:\n\n{ex.Message}\n\n" +
                    "Please check your internet connection and try again.",
                    "Update Check Error - Railax",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);
            }
        }
    }
}
