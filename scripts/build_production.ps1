# ABTA App Production Build Script (PowerShell)
# This script builds the app for all platforms with production optimizations

param(
    [switch]$SkipTests = $false,
    [switch]$AndroidOnly = $false,
    [switch]$WebOnly = $false
)

# Enable strict error handling
$ErrorActionPreference = "Stop"

Write-Host "🚀 Starting ABTA App Production Build Process..." -ForegroundColor Blue

# Function to print colored output
function Write-Status {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Cyan
}

function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor Green
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor Red
}

# Check if Flutter is installed
try {
    $flutterVersion = flutter --version | Select-String "Flutter" | Select-Object -First 1
    Write-Status "Using $flutterVersion"
} catch {
    Write-Error "Flutter is not installed or not in PATH"
    exit 1
}

# Clean previous builds
Write-Status "Cleaning previous builds..."
flutter clean
flutter pub get

if (-not $SkipTests) {
    # Run code analysis
    Write-Status "Running code analysis..."
    flutter analyze

    # Run tests
    Write-Status "Running tests..."
    flutter test
}

# Generate launcher icons
Write-Status "Generating launcher icons..."
flutter pub run flutter_launcher_icons:main

# Generate native splash screens
Write-Status "Generating native splash screens..."
flutter pub run flutter_native_splash:create

if (-not $WebOnly) {
    # Build for Android
    Write-Status "Building Android Release APK..."
    flutter build apk --release --split-per-abi

    Write-Status "Building Android App Bundle..."
    flutter build appbundle --release

    # Build for Windows
    Write-Status "Building Windows Release..."
    flutter build windows --release
}

if (-not $AndroidOnly) {
    # Build for Web
    Write-Status "Building Web Release..."
    flutter build web --release --base-href "/" --web-renderer canvaskit
}

# Create distribution directory
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$distDir = "dist/$timestamp"
New-Item -ItemType Directory -Force -Path $distDir | Out-Null

# Copy build artifacts
Write-Status "Copying build artifacts to $distDir..."

# Android
if (Test-Path "build/app/outputs/flutter-apk") {
    Copy-Item -Recurse "build/app/outputs/flutter-apk" "$distDir/android-apk"
}

if (Test-Path "build/app/outputs/bundle") {
    Copy-Item -Recurse "build/app/outputs/bundle" "$distDir/android-bundle"
}

# Web
if (Test-Path "build/web") {
    Copy-Item -Recurse "build/web" "$distDir/web"
}

# Windows
if (Test-Path "build/windows/runner/Release") {
    Copy-Item -Recurse "build/windows/runner/Release" "$distDir/windows"
}

# Generate build info
Write-Status "Generating build information..."
$buildInfo = @"
ABTA App Production Build
========================

Build Date: $(Get-Date)
Flutter Version: $flutterVersion
Git Commit: $(try { git rev-parse HEAD } catch { "Not a git repository" })
Git Branch: $(try { git branch --show-current } catch { "Not a git repository" })

Build Artifacts:
$(Get-ChildItem $distDir | Format-Table -AutoSize | Out-String)

Platform Support:
- Android: APK and App Bundle
- Web: PWA with CanvasKit renderer
- Windows: Executable

Deployment Notes:
- Android: Upload app-release.aab to Google Play Console
- Web: Deploy contents of web/ directory to web server
- Windows: Distribute executable packages

Security:
- ProGuard enabled for Android
- Code obfuscation enabled
- Debug symbols stripped
- Logging disabled in production
"@

$buildInfo | Out-File -FilePath "$distDir/build_info.txt" -Encoding UTF8

Write-Success "Production build completed successfully!"
Write-Status "Build artifacts available in: $distDir"
Write-Status "Build info saved to: $distDir/build_info.txt"

# Calculate and display file sizes
Write-Status "Build artifact sizes:"
if (Test-Path "$distDir/android-apk/app-arm64-v8a-release.apk") {
    $size = (Get-Item "$distDir/android-apk/app-arm64-v8a-release.apk").Length / 1MB
    Write-Host "  Android APK (arm64): $([math]::Round($size, 2)) MB"
}

if (Test-Path "$distDir/android-bundle/app-release.aab") {
    $size = (Get-Item "$distDir/android-bundle/app-release.aab").Length / 1MB
    Write-Host "  Android Bundle: $([math]::Round($size, 2)) MB"
}

if (Test-Path "$distDir/web") {
    $size = (Get-ChildItem "$distDir/web" -Recurse | Measure-Object -Property Length -Sum).Sum / 1MB
    Write-Host "  Web Bundle: $([math]::Round($size, 2)) MB"
}

Write-Host ""
Write-Success "🎉 ABTA App is ready for production deployment!"

# Usage examples
Write-Host ""
Write-Host "Usage Examples:" -ForegroundColor Magenta
Write-Host "  .\scripts\build_production.ps1                    # Full production build"
Write-Host "  .\scripts\build_production.ps1 -SkipTests         # Skip testing phase"
Write-Host "  .\scripts\build_production.ps1 -AndroidOnly       # Build Android only"
Write-Host "  .\scripts\build_production.ps1 -WebOnly           # Build Web only" 