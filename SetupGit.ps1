# ============================================
# Railax - Git Setup Script
# ============================================
# Initializes Git repository and configures
# GitHub remote for auto-updates and releases
# ============================================

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Railax Git Setup Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Get project directory
$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjectDir

# Check if git is already initialized
if (Test-Path ".git") {
    Write-Host "Git repository already initialized" -ForegroundColor Yellow
    Write-Host ""
    
    # Check current remote
    $CurrentRemote = git remote get-url origin 2>$null
    if ($CurrentRemote) {
        Write-Host "Current remote origin: $CurrentRemote" -ForegroundColor Cyan
        Write-Host ""
        
        $UpdateRemote = Read-Host "Update remote to GitHub? (Y/N)"
        if ($UpdateRemote -eq "Y" -or $UpdateRemote -eq "y") {
            git remote remove origin
            git remote add origin https://github.com/itzz-soorya/Railax_Vesrion.git
            Write-Host "Remote updated successfully" -ForegroundColor Green
        }
    } else {
        Write-Host "No remote configured" -ForegroundColor Yellow
        git remote add origin https://github.com/itzz-soorya/Railax_Vesrion.git
        Write-Host "Remote added successfully" -ForegroundColor Green
    }
} else {
    Write-Host "[1/5] Initializing Git repository..." -ForegroundColor Yellow
    git init
    Write-Host "      Repository initialized" -ForegroundColor Green
    
    Write-Host ""
    Write-Host "[2/5] Adding remote origin..." -ForegroundColor Yellow
    git remote add origin https://github.com/itzz-soorya/Railax_Vesrion.git
    Write-Host "      Remote added" -ForegroundColor Green
    
    Write-Host ""
    Write-Host "[3/5] Creating .gitignore..." -ForegroundColor Yellow
    
    # Create comprehensive .gitignore if it doesn't exist
    if (-not (Test-Path ".gitignore")) {
        @"
# Build results
[Bb]in/
[Oo]bj/
[Dd]ebug/
[Rr]elease/
x64/
x86/
[Ww][Ii][Nn]32/
[Aa][Rr][Mm]/
[Aa][Rr][Mm]64/
bld/
[Ll]og/
[Ll]ogs/

# Visual Studio cache/options
.vs/
*.suo
*.user
*.userosscache
*.sln.docstates

# User-specific files
*.rsuser
*.suo
*.user
*.userosscache
*.sln.docstates

# Build outputs
*.exe
*.dll
*.pdb
!bin/Release/net8.0-windows/win-x64/publish/*.exe

# NuGet Packages
*.nupkg
*.snupkg
packages/
!packages/build/

# Test results
[Tt]est[Rr]esult*/
[Bb]uild[Ll]og.*

# Publish folders
publish/
!publish/README.md

# Database files
*.db
*.db-shm
*.db-wal

# Temporary files
*.tmp
*.temp
~$*

# OS files
.DS_Store
Thumbs.db

# JetBrains Rider
.idea/
*.sln.iml

# VS Code
.vscode/
!.vscode/settings.json
!.vscode/tasks.json
!.vscode/launch.json
!.vscode/extensions.json
"@ | Out-File -FilePath ".gitignore" -Encoding utf8
        Write-Host "      .gitignore created" -ForegroundColor Green
    } else {
        Write-Host "      .gitignore already exists" -ForegroundColor Yellow
    }
    
    Write-Host ""
    Write-Host "[4/5] Renaming branch to main..." -ForegroundColor Yellow
    git branch -M main
    Write-Host "      Branch renamed" -ForegroundColor Green
    
    Write-Host ""
    Write-Host "[5/5] Creating initial commit..." -ForegroundColor Yellow
    git add .
    git commit -m "Initial commit: Railax with auto-update functionality"
    Write-Host "      Initial commit created" -ForegroundColor Green
}

# Display status
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  GIT SETUP COMPLETE!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Repository: https://github.com/itzz-soorya/Railax_Vesrion" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Ensure the GitHub repository exists" -ForegroundColor White
Write-Host "  2. Push to GitHub: git push -u origin main" -ForegroundColor White
Write-Host "  3. Create first release using: .\CreateRelease.ps1 -Version '1.0.0'" -ForegroundColor White
Write-Host ""

# Ask to push now
$PushNow = Read-Host "Push to GitHub now? (Y/N)"
if ($PushNow -eq "Y" -or $PushNow -eq "y") {
    Write-Host ""
    Write-Host "Pushing to GitHub..." -ForegroundColor Yellow
    
    git push -u origin main
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Successfully pushed to GitHub!" -ForegroundColor Green
        Write-Host ""
        Write-Host "You can now create releases using the CreateRelease.ps1 script" -ForegroundColor Cyan
    } else {
        Write-Host ""
        Write-Host "Push failed. Make sure:" -ForegroundColor Red
        Write-Host "  1. The repository exists on GitHub" -ForegroundColor Yellow
        Write-Host "  2. You have write access to the repository" -ForegroundColor Yellow
        Write-Host "  3. You are authenticated (use 'git config --global credential.helper manager')" -ForegroundColor Yellow
    }
}
