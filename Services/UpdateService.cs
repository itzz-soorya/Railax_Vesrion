using System;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Reflection;
using System.Threading.Tasks;
using Newtonsoft.Json.Linq;

namespace UserModule.Services
{
    public class UpdateService
    {
        private readonly string _githubOwner;
        private readonly string _githubRepo;
        private readonly HttpClient _httpClient;

        public string CurrentVersion { get; private set; }
        public string LatestVersion { get; private set; }
        public string DownloadUrl { get; private set; }
        public string ReleaseNotes { get; private set; }

        public UpdateService(string githubOwner, string githubRepo)
        {
            _githubOwner = githubOwner;
            _githubRepo = githubRepo;
            _httpClient = new HttpClient();
            _httpClient.DefaultRequestHeaders.UserAgent.ParseAdd("Railax/1.0");
            
            var version = Assembly.GetExecutingAssembly().GetName().Version;
            CurrentVersion = $"{version.Major}.{version.Minor}.{version.Build}";
        }

        /// <summary>
        /// Checks for updates from GitHub releases
        /// </summary>
        /// <returns>True if a newer version is available</returns>
        public async Task<bool> CheckForUpdatesAsync()
        {
            try
            {
                var apiUrl = $"https://api.github.com/repos/{_githubOwner}/{_githubRepo}/releases/latest";
                var response = await _httpClient.GetStringAsync(apiUrl);
                var releaseData = JObject.Parse(response);

                var tagName = releaseData["tag_name"]?.ToString();
                if (string.IsNullOrEmpty(tagName))
                    return false;

                LatestVersion = tagName.TrimStart('v');
                ReleaseNotes = releaseData["body"]?.ToString() ?? "No release notes available.";

                var assets = releaseData["assets"] as JArray;
                if (assets != null && assets.Count > 0)
                {
                    // Look for .exe installer
                    var installer = assets.FirstOrDefault(a => 
                    {
                        var name = a["name"]?.ToString()?.ToLower();
                        return name?.EndsWith(".exe") == true || name?.EndsWith(".msi") == true;
                    });

                    if (installer != null)
                    {
                        DownloadUrl = installer["browser_download_url"]?.ToString();
                    }
                }

                return CompareVersions(CurrentVersion, LatestVersion) < 0;
            }
            catch (HttpRequestException ex)
            {
                throw new Exception($"Network error while checking for updates: {ex.Message}", ex);
            }
            catch (Exception ex)
            {
                throw new Exception($"Failed to check for updates: {ex.Message}", ex);
            }
        }

        /// <summary>
        /// Downloads the update installer to temporary folder
        /// </summary>
        /// <returns>Path to the downloaded installer</returns>
        public async Task<string> DownloadUpdateAsync(IProgress<int> progress = null)
        {
            if (string.IsNullOrEmpty(DownloadUrl))
                throw new Exception("No download URL available.");

            try
            {
                var fileName = Path.GetFileName(new Uri(DownloadUrl).LocalPath);
                var tempPath = Path.Combine(Path.GetTempPath(), fileName);

                using (var response = await _httpClient.GetAsync(DownloadUrl, HttpCompletionOption.ResponseHeadersRead))
                {
                    response.EnsureSuccessStatusCode();

                    var totalBytes = response.Content.Headers.ContentLength ?? 0;
                    var downloadedBytes = 0L;

                    using (var contentStream = await response.Content.ReadAsStreamAsync())
                    using (var fileStream = new FileStream(tempPath, FileMode.Create, FileAccess.Write, FileShare.None, 8192, true))
                    {
                        var buffer = new byte[8192];
                        int bytesRead;

                        while ((bytesRead = await contentStream.ReadAsync(buffer, 0, buffer.Length)) > 0)
                        {
                            await fileStream.WriteAsync(buffer, 0, bytesRead);
                            downloadedBytes += bytesRead;

                            if (totalBytes > 0 && progress != null)
                            {
                                var percentComplete = (int)((downloadedBytes * 100) / totalBytes);
                                progress.Report(percentComplete);
                            }
                        }
                    }
                }

                return tempPath;
            }
            catch (Exception ex)
            {
                throw new Exception($"Failed to download update: {ex.Message}", ex);
            }
        }

        /// <summary>
        /// Compares two version strings
        /// </summary>
        /// <returns>-1 if version1 < version2, 0 if equal, 1 if version1 > version2</returns>
        private int CompareVersions(string version1, string version2)
        {
            try
            {
                var v1Parts = version1.Split('.').Select(int.Parse).ToArray();
                var v2Parts = version2.Split('.').Select(int.Parse).ToArray();

                int maxLength = Math.Max(v1Parts.Length, v2Parts.Length);

                for (int i = 0; i < maxLength; i++)
                {
                    int v1Part = i < v1Parts.Length ? v1Parts[i] : 0;
                    int v2Part = i < v2Parts.Length ? v2Parts[i] : 0;

                    if (v1Part < v2Part) return -1;
                    if (v1Part > v2Part) return 1;
                }

                return 0;
            }
            catch
            {
                return 0;
            }
        }
    }
}
