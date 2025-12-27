# Railax - Railway Ticket Booking System

A modern WPF desktop application for railway ticket booking and management with automatic update functionality.

## 🚀 Features

- **Railway Ticket Booking**: Comprehensive booking system for railway tickets
- **Billing & Payment**: Integrated billing and payment processing
- **QR Code Scanning**: Scan and verify tickets using QR codes
- **Auto-Update**: Automatic update notifications from GitHub releases
- **Offline Mode**: Support for offline booking storage
- **Receipt Printing**: Generate and print booking receipts
- **User Management**: Login and user authentication system

## 📋 Requirements

- Windows 10/11 (x64)
- .NET 8.0 Runtime (included in self-contained build)
- Internet connection (for auto-updates and online booking)

## 🔄 Auto-Update System

Railax includes an automatic update system that:
- Checks for new releases on GitHub when the app starts
- Shows a notification when updates are available
- Downloads and installs updates with a single click
- Displays release notes for each version

### How Updates Work

1. App checks GitHub API for latest release on startup
2. Compares current version with latest release
3. If newer version exists, prompts user to update
4. Downloads the new installer from GitHub releases
5. Launches installer and closes current app

## 🛠️ Building from Source

### Prerequisites

- Visual Studio 2022 or later
- .NET 8.0 SDK
- Windows 10/11 development environment

### Build Self-Contained Executable

Use the provided PowerShell script:

```powershell
.\BuildRelease.ps1 -Version "1.0.0"
```

Or manually:

```powershell
dotnet publish UserModule.csproj `
  -c Release `
  -r win-x64 `
  --self-contained true `
  -p:PublishSingleFile=true `
  -p:IncludeNativeLibrariesForSelfExtract=true `
  -p:EnableCompressionInSingleFile=true `
  -p:PublishReadyToRun=true
```

Output will be in: `bin\Release\net8.0-windows\win-x64\publish\Railax.exe`

## 📦 Creating a Release

### Option 1: Using the Release Script (Recommended)

```powershell
.\CreateRelease.ps1 -Version "1.0.1" -Message "Bug fixes and improvements"
```

This script will:
1. Update version in project file
2. Build the release
3. Commit changes
4. Create Git tag
5. Push to GitHub

Then manually:
1. Go to [GitHub Releases](https://github.com/itzz-soorya/Railax_Vesrion/releases/new)
2. Select the tag (e.g., `v1.0.1`)
3. Upload `Railax.exe` from the publish folder
4. Add release notes
5. Click "Publish release"

### Option 2: Manual Process

1. **Update version** in `UserModule.csproj`:
   ```xml
   <Version>1.0.1</Version>
   ```

2. **Build the release**:
   ```powershell
   .\BuildRelease.ps1 -Version "1.0.1"
   ```

3. **Commit and tag**:
   ```powershell
   git add .
   git commit -m "Release v1.0.1"
   git tag v1.0.1
   git push origin main
   git push origin v1.0.1
   ```

4. **Create GitHub release**:
   - Go to repository releases page
   - Click "Draft a new release"
   - Choose tag `v1.0.1`
   - Upload `Railax.exe`
   - Add release notes
   - Publish

### Option 3: Automatic via GitHub Actions

The repository includes a GitHub Actions workflow that automatically builds and creates releases when you push a tag:

```powershell
git tag v1.0.1
git push origin v1.0.1
```

The workflow will:
- Build the self-contained executable
- Create a GitHub release
- Upload the executable as a release asset

## 🧪 Testing Auto-Update

1. **Create initial release** (v1.0.0):
   ```powershell
   .\CreateRelease.ps1 -Version "1.0.0" -Message "Initial release"
   ```

2. **Run the v1.0.0 executable** from the published folder

3. **Make a change** (e.g., update UI text, change colors)

4. **Create new release** (v1.0.1):
   ```powershell
   .\CreateRelease.ps1 -Version "1.0.1" -Message "UI improvements"
   ```

5. **Run v1.0.0 again** - it should detect the update and prompt you to download v1.0.1

## 📁 Project Structure

```
Railax/
├── .github/workflows/      # GitHub Actions workflows
├── Assets/                 # Application assets and images
├── Components/             # Reusable UI components
├── Data/                   # Database management
├── Helpers/                # Helper utilities
├── Logs/                   # Logging functionality
├── Models/                 # Data models
├── Services/               # Business logic services
│   └── UpdateService.cs   # Auto-update service
├── Storage/                # Local storage management
├── Views/                  # XAML views and pages
├── BuildRelease.ps1        # Build script
├── CreateRelease.ps1       # Release creation script
├── MainWindow.xaml         # Main application window
└── UserModule.csproj       # Project file
```

## 🔧 Configuration

### Update Service Configuration

The auto-update service is configured in [MainWindow.xaml.cs](MainWindow.xaml.cs):

```csharp
_updateService = new UpdateService("itzz-soorya", "Railax_Vesrion");
```

To change the GitHub repository:
1. Update the constructor parameters
2. Ensure the repository is public or provide authentication

## 🐛 Troubleshooting

### App doesn't run after download
**Problem**: Only .exe uploaded without dependencies  
**Solution**: Build as self-contained using the provided scripts

### Update check fails
**Problem**: Network error or GitHub API rate limiting  
**Solution**: 
- Check internet connection
- Verify repository is public
- Check GitHub username and repo name in code

### No update detected
**Problem**: Version comparison not working  
**Solution**:
- Ensure version format is `X.Y.Z` (e.g., `1.0.0`)
- GitHub tag should be `vX.Y.Z` (e.g., `v1.0.0`)
- Check version in `.csproj` matches expected version

### Download fails
**Problem**: No .exe file in GitHub release assets  
**Solution**:
- Ensure you uploaded the .exe file to the release
- File must be in the "Assets" section
- File extension must be `.exe` or `.msi`

## 📝 Version History

### Version 1.0.0 (Initial Release)
- Railway ticket booking system
- User authentication
- Billing and payment processing
- QR code scanning
- Receipt printing
- Auto-update functionality

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📄 License

Copyright © 2025 Railax. All rights reserved.

## 👤 Author

- GitHub: [@itzz-soorya](https://github.com/itzz-soorya)
- Repository: [Railax_Vesrion](https://github.com/itzz-soorya/Railax_Vesrion)

## 🙏 Acknowledgments

- Built with .NET 8.0 and WPF
- Uses Newtonsoft.Json for JSON parsing
- ZXing.Net for QR code functionality
- Auto-update system inspired by industry best practices

---

**Need help?** Create an issue on [GitHub Issues](https://github.com/itzz-soorya/Railax_Vesrion/issues)
