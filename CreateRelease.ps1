# ============================================
# Railax - Create GitHub Release Script
# ============================================
# This script helps you create a new release
# with proper versioning and Git tagging.
# ============================================

param(
    [Parameter(Mandatory=$true)]
    [string]$Version,
    
    [Parameter(Mandatory=$false)]
    [string]$Message = "Release v$Version"
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Railax Release Creation Script" -ForegroundColor Cyan
Write-Host "  Version: $Version" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Validate version format
if ($Version -notmatch '^\d+\.\d+\.\d+$') {
    Write-Host "ERROR: Version must be in format X.Y.Z (e.g., 1.0.0)" -ForegroundColor Red
    exit 1
}

# Get project directory
$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjectDir

# Check if git is initialized
if (-not (Test-Path ".git")) {
    Write-Host "ERROR: Git repository not initialized" -ForegroundColor Red
    Write-Host "Run: git init" -ForegroundColor Yellow
    exit 1
}

# Check for uncommitted changes
$GitStatus = git status --porcelain
if ($GitStatus) {
    Write-Host "WARNING: You have uncommitted changes:" -ForegroundColor Yellow
    Write-Host $GitStatus -ForegroundColor Gray
    Write-Host ""
    $Continue = Read-Host "Continue anyway? (Y/N)"
    if ($Continue -ne "Y" -and $Continue -ne "y") {
        Write-Host "Aborted" -ForegroundColor Red
        exit 1
    }
}

# Update version in project file
Write-Host "[1/5] Updating version in project file..." -ForegroundColor Yellow
$ProjectFile = "UserModule.csproj"
$Content = Get-Content $ProjectFile -Raw
$Content = $Content -replace '<Version>[\d\.]+</Version>', "<Version>$Version</Version>"
Set-Content $ProjectFile -Value $Content
Write-Host "      Updated to version $Version" -ForegroundColor Green

# Build release
Write-Host ""
Write-Host "[2/5] Building release..." -ForegroundColor Yellow
& .\BuildRelease.ps1 -Version $Version
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Build failed" -ForegroundColor Red
    exit 1
}

# Commit changes
Write-Host ""
Write-Host "[3/5] Committing changes..." -ForegroundColor Yellow
git add .
git commit -m "Release v$Version - $Message"
if ($LASTEXITCODE -ne 0) {
    Write-Host "WARNING: Commit failed or no changes to commit" -ForegroundColor Yellow
}
Write-Host "      Changes committed" -ForegroundColor Green

# Create tag
Write-Host ""
Write-Host "[4/5] Creating Git tag..." -ForegroundColor Yellow
git tag -a "v$Version" -m "Release v$Version"
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Failed to create tag" -ForegroundColor Red
    exit 1
}
Write-Host "      Tag v$Version created" -ForegroundColor Green

# Push to GitHub
Write-Host ""
Write-Host "[5/5] Pushing to GitHub..." -ForegroundColor Yellow
git push origin main
git push origin "v$Version"
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Failed to push to GitHub" -ForegroundColor Red
    Write-Host "       Make sure remote 'origin' is configured" -ForegroundColor Yellow
    exit 1
}
Write-Host "      Pushed to GitHub" -ForegroundColor Green

# Final instructions
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  RELEASE PREPARED SUCCESSFULLY!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Go to: https://github.com/itzz-soorya/Railax_Vesrion/releases/new" -ForegroundColor White
Write-Host "  2. Select tag: v$Version" -ForegroundColor White
Write-Host "  3. Title: Railax v$Version" -ForegroundColor White
Write-Host "  4. Upload: bin\Release\net8.0-windows\win-x64\publish\Railax.exe" -ForegroundColor White
Write-Host "  5. Add release notes and click 'Publish release'" -ForegroundColor White
Write-Host ""

# Open GitHub releases page
$OpenGitHub = Read-Host "Open GitHub releases page? (Y/N)"
if ($OpenGitHub -eq "Y" -or $OpenGitHub -eq "y") {
    Start-Process "https://github.com/itzz-soorya/Railax_Vesrion/releases/new"
}
