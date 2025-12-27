# 🚀 Railax Auto-Update Quick Start Guide

This guide will help you set up and test the auto-update functionality in 15 minutes.

## Prerequisites

- Windows 10/11
- .NET 8.0 SDK installed
- Git installed
- GitHub account with repository access

## Step 1: Setup Git Repository (2 minutes)

Run the setup script:

```powershell
.\SetupGit.ps1
```

This will:
- Initialize Git repository
- Configure GitHub remote
- Create initial commit
- Optionally push to GitHub

**Or manually:**

```powershell
git init
git add README.md
git commit -m "first commit"
git branch -M main
git remote add origin https://github.com/itzz-soorya/Railax_Vesrion.git
git push -u origin main
```

## Step 2: Build First Release v1.0.0 (3 minutes)

```powershell
.\BuildRelease.ps1 -Version "1.0.0"
```

The executable will be at:
```
bin\Release\net8.0-windows\win-x64\publish\Railax.exe
```

**File size should be ~150-180 MB** (includes .NET runtime)

## Step 3: Create GitHub Release v1.0.0 (3 minutes)

### Option A: Using Script (Recommended)

```powershell
.\CreateRelease.ps1 -Version "1.0.0" -Message "Initial release with auto-update"
```

Then:
1. Open the GitHub releases page (script will offer to open it)
2. Select tag `v1.0.0`
3. Upload `Railax.exe` from the publish folder
4. Add description: "Initial release of Railax with auto-update functionality"
5. Click "Publish release"

### Option B: Manual

1. Go to: https://github.com/itzz-soorya/Railax_Vesrion/releases/new
2. Click "Choose a tag" → Type `v1.0.0` → Create new tag
3. Title: `Railax v1.0.0`
4. Description: `Initial release with auto-update functionality`
5. Upload `Railax.exe` from `bin\Release\net8.0-windows\win-x64\publish\`
6. Click "Publish release"

## Step 4: Test v1.0.0 (2 minutes)

1. Navigate to the publish folder:
   ```powershell
   cd bin\Release\net8.0-windows\win-x64\publish
   ```

2. Run `Railax.exe`

3. You should see the login screen - version is 1.0.0

4. No update notification (you're on the latest version)

## Step 5: Create v1.0.1 for Testing (3 minutes)

### Make a visible change

Open [MainWindow.xaml.cs](MainWindow.xaml.cs) and modify the title or add a test message, or just change the version.

### Build and release v1.0.1

```powershell
.\CreateRelease.ps1 -Version "1.0.1" -Message "Testing auto-update functionality"
```

### Create GitHub Release v1.0.1

1. Go to releases page (script opens it)
2. Select tag `v1.0.1`
3. Upload the new `Railax.exe`
4. Add description: "Testing auto-update - minor UI improvements"
5. Publish

## Step 6: Test Auto-Update! (2 minutes)

1. **Run the v1.0.0 executable** (from the original publish folder or copy it elsewhere first)

2. **On startup**, you should see:
   ```
   ┌─────────────────────────────────────┐
   │  Update Available - Railax          │
   ├─────────────────────────────────────┤
   │  A new version of Railax is         │
   │  available!                         │
   │                                     │
   │  Current version: 1.0.0             │
   │  Latest version: 1.0.1              │
   │                                     │
   │  Release Notes:                     │
   │  Testing auto-update - minor UI     │
   │  improvements                       │
   │                                     │
   │  Would you like to download and     │
   │  install the update now?            │
   │                                     │
   │     [ Yes ]         [ No ]          │
   └─────────────────────────────────────┘
   ```

3. **Click "Yes"**

4. **Watch the download progress**:
   - Progress bar shows download percentage
   - When complete, installer launches
   - App closes automatically

5. **Run the installer** (if it doesn't auto-launch)

6. **Verify** the update worked by checking the version

## 🎉 Success!

You now have a working auto-update system!

## Common Commands

### Build release
```powershell
.\BuildRelease.ps1 -Version "1.0.2"
```

### Create and push release
```powershell
.\CreateRelease.ps1 -Version "1.0.2" -Message "Bug fixes"
```

### Check Git status
```powershell
git status
```

### View tags
```powershell
git tag
```

### Push existing repository
```powershell
git remote add origin https://github.com/itzz-soorya/Railax_Vesrion.git
git branch -M main
git push -u origin main
```

## Troubleshooting

### "No update detected"
- Check version in `UserModule.csproj` matches what you expect
- Ensure GitHub release tag is `v1.0.1` (with lowercase 'v')
- Verify .exe file is uploaded to the release

### "Download fails"
- Check file size - should be ~150 MB, not 149 KB
- Ensure the .exe is in release "Assets" section
- Try downloading manually from GitHub to test

### "Build fails"
- Run `dotnet restore` first
- Check .NET 8.0 SDK is installed: `dotnet --version`
- Clear bin/obj folders and rebuild

### "Can't push to GitHub"
- Ensure repository exists on GitHub
- Check you have write access
- Configure credentials: `git config --global credential.helper manager`

## File Structure Reference

```
Railax/
├── .github/workflows/release.yml   # Auto-build on tag push
├── BuildRelease.ps1                # Build executable
├── CreateRelease.ps1               # Create & publish release
├── SetupGit.ps1                    # Initialize Git
├── README.md                       # Documentation
├── QUICKSTART.md                   # This file
├── Services/UpdateService.cs       # Auto-update logic
└── MainWindow.xaml.cs              # Update integration
```

## Next Steps

1. **Customize the app** - Add your features
2. **Create releases** - Use semantic versioning (Major.Minor.Patch)
3. **Add release notes** - Describe what changed in each version
4. **Test updates** - Always test on old versions before releasing
5. **Monitor usage** - Check GitHub release download counts

## Need Help?

- **GitHub Issues**: https://github.com/itzz-soorya/Railax_Vesrion/issues
- **Check README.md** for detailed documentation
- **Review code** in `Services/UpdateService.cs`

---

**Pro Tip**: Keep a copy of each version executable for testing updates!
