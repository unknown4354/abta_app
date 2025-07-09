#!/usr/bin/env pwsh

# ABTA Debug Build Script for Client Testing
# This script builds a debug APK with relaxed security for testing purposes

Write-Host "🔧 Building ABTA Debug APK for Client Testing..." -ForegroundColor Green
Write-Host "⚠️  This build has relaxed security - FOR TESTING ONLY!" -ForegroundColor Yellow

# Clean previous builds
Write-Host "🧹 Cleaning previous builds..." -ForegroundColor Blue
flutter clean

# Get dependencies
Write-Host "📦 Getting dependencies..." -ForegroundColor Blue
flutter pub get

# Build debug APK
Write-Host "🏗️  Building debug APK..." -ForegroundColor Blue
flutter build apk --debug --split-per-abi

# Check if build was successful
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Debug APK built successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "📱 APK Location:" -ForegroundColor Cyan
    Write-Host "   build/app/outputs/flutter-apk/app-debug.apk" -ForegroundColor White
    Write-Host ""
    Write-Host "📋 Testing Information:" -ForegroundColor Cyan
    Write-Host "   • This APK uses test phone numbers from Firebase Console" -ForegroundColor White
    Write-Host "   • reCAPTCHA verification is disabled for easier testing" -ForegroundColor White
    Write-Host "   • App Check is disabled for debug testing" -ForegroundColor White
    Write-Host "   • Real OTP will be sent to configured test numbers" -ForegroundColor White
    Write-Host ""
    Write-Host "🔐 Test Phone Numbers (configured in Firebase Console):" -ForegroundColor Cyan
    Write-Host "   • Make sure test numbers are added in Firebase Authentication" -ForegroundColor White
    Write-Host "   • Test numbers will receive real OTP codes" -ForegroundColor White
    Write-Host ""
    Write-Host "📤 Send the following file to your client:" -ForegroundColor Green
    Write-Host "   build/app/outputs/flutter-apk/app-debug.apk" -ForegroundColor Yellow
}
else {
    Write-Host "❌ Build failed!" -ForegroundColor Red
    Write-Host "Please check the error messages above." -ForegroundColor Red
    exit 1
} 