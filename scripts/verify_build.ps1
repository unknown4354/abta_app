# ABTA App Build Verification Script
# This script verifies the production build outputs

Write-Host "=== ABTA App Build Verification - Version 1.0.0+1 ===" -ForegroundColor Green
Write-Host ""

# Check APK file
$apkPath = "build/app/outputs/flutter-apk/app-release.apk"
if (Test-Path $apkPath) {
    $apkSize = (Get-Item $apkPath).Length / 1MB
    Write-Host "✅ APK File Found:" -ForegroundColor Green
    Write-Host "   Path: $apkPath"
    Write-Host "   Size: $([math]::Round($apkSize, 1)) MB"
    
    # Check SHA1
    $sha1Path = "$apkPath.sha1"
    if (Test-Path $sha1Path) {
        $sha1 = Get-Content $sha1Path
        Write-Host "   SHA1: $sha1"
    }
} else {
    Write-Host "❌ APK File Not Found!" -ForegroundColor Red
}

Write-Host ""

# Check AAB file
$aabPath = "build/app/outputs/bundle/release/app-release.aab"
if (Test-Path $aabPath) {
    $aabSize = (Get-Item $aabPath).Length / 1MB
    Write-Host "✅ App Bundle (AAB) Found:" -ForegroundColor Green
    Write-Host "   Path: $aabPath"
    Write-Host "   Size: $([math]::Round($aabSize, 1)) MB"
} else {
    Write-Host "❌ App Bundle (AAB) Not Found!" -ForegroundColor Red
}

Write-Host ""

# Check version in pubspec.yaml
$pubspecPath = "pubspec.yaml"
if (Test-Path $pubspecPath) {
    $pubspecContent = Get-Content $pubspecPath
    $versionLine = $pubspecContent | Where-Object { $_ -match "version:" }
    if ($versionLine) {
        Write-Host "✅ Version in pubspec.yaml:" -ForegroundColor Green
        Write-Host "   $versionLine"
    }
}

Write-Host ""
Write-Host "=== Build Verification Complete ===" -ForegroundColor Green
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "1. Upload AAB to Google Play Console"
Write-Host "2. Test APK on multiple devices"
Write-Host "3. Monitor Crashlytics for any issues"
Write-Host "4. Track analytics for user engagement"
