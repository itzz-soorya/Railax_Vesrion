# ============================================
# Railax - Build Release Script
# ============================================
# This script builds a self-contained, single-file executable
# for Windows x64 with all dependencies included.
# ============================================

param(
    [Parameter(Mandatory=$false)]
    [string]$Version = "1.0.0"
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Railax Release Build Script" -ForegroundColor Cyan
Write-Host "  Version: $Version" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Get the project directory
$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectFile = Join-Path $ProjectDir "UserModule.csproj"
$OutputDir = Join-Path $ProjectDir "bin\Release\net8.0-windows\win-x64\publish"

if (-not (Test-Path $ProjectFile)) {
    Write-Host "ERROR: Project file not found at $ProjectFile" -ForegroundColor Red
    exit 1
}

# Clean previous builds
Write-Host "[1/4] Cleaning previous builds..." -ForegroundColor Yellow
if (Test-Path $OutputDir) {
    Remove-Item -Path $OutputDir -Recurse -Force
    Write-Host "      Cleaned output directory" -ForegroundColor Green
}

# Restore dependencies
Write-Host ""
Write-Host "[2/4] Restoring NuGet packages..." -ForegroundColor Yellow
dotnet restore $ProjectFile
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Failed to restore packages" -ForegroundColor Red
    exit 1
}
Write-Host "      Packages restored successfully" -ForegroundColor Green

# Build and publish
Write-Host ""
Write-Host "[3/4] Building self-contained executable..." -ForegroundColor Yellow
Write-Host "      This may take a few minutes..." -ForegroundColor Gray

dotnet publish $ProjectFile `
    -c Release `
    -r win-x64 `
    --self-contained true `
    -p:PublishSingleFile=true `
    -p:IncludeNativeLibrariesForSelfExtract=true `
    -p:EnableCompressionInSingleFile=true `
    -p:PublishReadyToRun=true `
    -p:Version=$Version

if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Build failed" -ForegroundColor Red
    exit 1
}
Write-Host "      Build completed successfully" -ForegroundColor Green

# Verify output
Write-Host ""
Write-Host "[4/4] Verifying build output..." -ForegroundColor Yellow

$ExePath = Join-Path $OutputDir "Railax.exe"
if (Test-Path $ExePath) {
    $FileSize = (Get-Item $ExePath).Length
    $FileSizeMB = [math]::Round($FileSize / 1MB, 2)
    
    Write-Host "      ✓ Executable found: $ExePath" -ForegroundColor Green
    Write-Host "      ✓ File size: $FileSizeMB MB" -ForegroundColor Green
    
    if ($FileSizeMB -lt 10) {
        Write-Host "      WARNING: File size is unusually small. Build might be incomplete!" -ForegroundColor Yellow
    }
} else {
    Write-Host "      ERROR: Executable not found at $ExePath" -ForegroundColor Red
    exit 1
}

# Success message
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  BUILD SUCCESSFUL!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Output location:" -ForegroundColor Cyan
Write-Host "  $ExePath" -ForegroundColor White
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Test the executable" -ForegroundColor White
Write-Host "  2. Create a GitHub release with tag v$Version" -ForegroundColor White
Write-Host "  3. Upload Railax.exe as a release asset" -ForegroundColor White
Write-Host ""

# Open output folder
$OpenFolder = Read-Host "Open output folder? (Y/N)"
if ($OpenFolder -eq "Y" -or $OpenFolder -eq "y") {
    explorer.exe $OutputDir
}
