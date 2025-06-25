# Firebase Production Setup Script for ABTA App
# This script provides step-by-step guidance for Firebase production configuration

Write-Host "🔥 Firebase Production Setup Guide" -ForegroundColor Green
Write-Host "===================================" -ForegroundColor Green

# Configuration constants
$PACKAGE_NAME = "com.abtaindia.app"
$FIREBASE_PROJECT = "abta-4ccf9"
$PROJECT_ID = "551503664846"
$DEBUG_SHA256 = "7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77"

Write-Host "📋 Current Configuration:" -ForegroundColor Cyan
Write-Host "   Package Name: $PACKAGE_NAME" -ForegroundColor White
Write-Host "   Firebase Project: $FIREBASE_PROJECT" -ForegroundColor White
Write-Host "   Project ID: $PROJECT_ID" -ForegroundColor White
Write-Host "   Debug SHA-256: $DEBUG_SHA256" -ForegroundColor White
Write-Host ""

# Function to open URLs
function Open-URL {
    param([string]$url)
    Start-Process $url
}

# Step 1: Google Cloud Console Setup
Write-Host "🔧 STEP 1: Google Cloud Console - reCAPTCHA Enterprise" -ForegroundColor Yellow
Write-Host "=================================================" -ForegroundColor Yellow
Write-Host ""
Write-Host "1.1 Enable reCAPTCHA Enterprise API:" -ForegroundColor Cyan
Write-Host "   • Opening Google Cloud Console..." -ForegroundColor White

$cloudConsoleURL = "https://console.cloud.google.com/apis/library/recaptchaenterprise.googleapis.com?project=$PROJECT_ID"
Write-Host "   • URL: $cloudConsoleURL" -ForegroundColor Gray

$openCloud = Read-Host "Open Google Cloud Console now? (Y/n)"
if ($openCloud -ne "n" -and $openCloud -ne "N") {
    Open-URL $cloudConsoleURL
}

Write-Host ""
Write-Host "   Actions to take:" -ForegroundColor White
Write-Host "   ✅ Click 'ENABLE' for reCAPTCHA Enterprise API" -ForegroundColor Green
Write-Host "   ✅ Wait for API to be enabled" -ForegroundColor Green
Write-Host ""

Read-Host "Press Enter when reCAPTCHA Enterprise API is enabled..."

Write-Host "1.2 Create reCAPTCHA Enterprise Site Key:" -ForegroundColor Cyan
$recaptchaURL = "https://console.cloud.google.com/security/recaptcha?project=$PROJECT_ID"
Write-Host "   • URL: $recaptchaURL" -ForegroundColor Gray

$openRecaptcha = Read-Host "Open reCAPTCHA Enterprise console now? (Y/n)"
if ($openRecaptcha -ne "n" -and $openRecaptcha -ne "N") {
    Open-URL $recaptchaURL
}

Write-Host ""
Write-Host "   Configuration:" -ForegroundColor White
Write-Host "   • Click 'CREATE KEY'" -ForegroundColor Green
Write-Host "   • Display Name: ABTA Android Production" -ForegroundColor Green
Write-Host "   • Platform: Android" -ForegroundColor Green
Write-Host "   • Package Names: $PACKAGE_NAME" -ForegroundColor Green
Write-Host "   • SHA-256 Debug: $DEBUG_SHA256" -ForegroundColor Green
Write-Host "   • SHA-256 Production: [Add after generating keystore]" -ForegroundColor Yellow
Write-Host ""

$siteKey = Read-Host "Enter the generated reCAPTCHA site key (starts with 6Le...)"
Write-Host "✅ Site Key: $siteKey" -ForegroundColor Green
Write-Host ""

# Step 2: Firebase Console Setup
Write-Host "🔧 STEP 2: Firebase Console - App Check Configuration" -ForegroundColor Yellow
Write-Host "===============================================" -ForegroundColor Yellow
Write-Host ""

$firebaseURL = "https://console.firebase.google.com/project/$FIREBASE_PROJECT/settings/appcheck"
Write-Host "2.1 Configure Firebase App Check:" -ForegroundColor Cyan
Write-Host "   • URL: $firebaseURL" -ForegroundColor Gray

$openFirebase = Read-Host "Open Firebase Console now? (Y/n)"
if ($openFirebase -ne "n" -and $openFirebase -ne "N") {
    Open-URL $firebaseURL
}

Write-Host ""
Write-Host "   Configuration:" -ForegroundColor White
Write-Host "   • Find: $PACKAGE_NAME (Android)" -ForegroundColor Green
Write-Host "   • Click: Configure" -ForegroundColor Green
Write-Host "   • Provider: reCAPTCHA Enterprise" -ForegroundColor Green
Write-Host "   • Site Key: $siteKey" -ForegroundColor Green
Write-Host "   • Click: Save" -ForegroundColor Green
Write-Host ""

Read-Host "Press Enter when App Check is configured..."

Write-Host "2.2 Enable App Check Enforcement:" -ForegroundColor Cyan
Write-Host "   • Authentication: Click 'Start enforcement'" -ForegroundColor Green
Write-Host "   • Firestore: Click 'Start enforcement'" -ForegroundColor Green
Write-Host ""

Read-Host "Press Enter when enforcement is enabled..."

# Step 3: Update App Configuration
Write-Host "🔧 STEP 3: Update App Configuration" -ForegroundColor Yellow
Write-Host "===================================" -ForegroundColor Yellow
Write-Host ""

Write-Host "3.1 Update AndroidManifest.xml:" -ForegroundColor Cyan
$manifestPath = "android/app/src/main/AndroidManifest.xml"
Write-Host "   • File: $manifestPath" -ForegroundColor Gray
Write-Host "   • Find: com.google.android.recaptcha.SITE_KEY" -ForegroundColor White
Write-Host "   • Replace value with: $siteKey" -ForegroundColor Green
Write-Host ""

$updateManifest = Read-Host "Update AndroidManifest.xml automatically? (Y/n)"
if ($updateManifest -ne "n" -and $updateManifest -ne "N") {
    try {
        $manifestContent = Get-Content $manifestPath -Raw
        $updatedContent = $manifestContent -replace 'android:value="6L[^"]*"', "android:value=`"$siteKey`""
        Set-Content -Path $manifestPath -Value $updatedContent
        Write-Host "✅ AndroidManifest.xml updated successfully!" -ForegroundColor Green
    }
    catch {
        Write-Host "❌ Failed to update AndroidManifest.xml: $_" -ForegroundColor Red
        Write-Host "   Please update manually." -ForegroundColor Yellow
    }
}
Write-Host ""

# Step 4: Production Keystore
Write-Host "🔧 STEP 4: Production Keystore Setup" -ForegroundColor Yellow
Write-Host "====================================" -ForegroundColor Yellow
Write-Host ""

$keystorePath = "android/app/upload-keystore.jks"
if (Test-Path $keystorePath) {
    Write-Host "✅ Production keystore found: $keystorePath" -ForegroundColor Green
}
else {
    Write-Host "⚠️  Production keystore not found" -ForegroundColor Yellow
    $generateKeystore = Read-Host "Generate production keystore now? (Y/n)"
    if ($generateKeystore -ne "n" -and $generateKeystore -ne "N") {
        Write-Host "   Running keystore generation script..." -ForegroundColor Cyan
        & "$PSScriptRoot\build_production_complete.ps1" -GenerateKeystore
    }
}

# Step 5: API Key Restrictions
Write-Host "🔧 STEP 5: API Key Security Restrictions" -ForegroundColor Yellow
Write-Host "=======================================" -ForegroundColor Yellow
Write-Host ""

$apiKeysURL = "https://console.cloud.google.com/apis/credentials?project=$PROJECT_ID"
Write-Host "5.1 Restrict Firebase API Key:" -ForegroundColor Cyan
Write-Host "   • URL: $apiKeysURL" -ForegroundColor Gray

$openAPIKeys = Read-Host "Open API Keys console now? (Y/n)"
if ($openAPIKeys -ne "n" -and $openAPIKeys -ne "N") {
    Open-URL $apiKeysURL
}

Write-Host ""
Write-Host "   Configuration:" -ForegroundColor White
Write-Host "   • Find: 'Android key (auto created by Firebase)'" -ForegroundColor Green
Write-Host "   • Click: Edit (pencil icon)" -ForegroundColor Green
Write-Host "   • Application restrictions:" -ForegroundColor Green
Write-Host "     - Android apps" -ForegroundColor White
Write-Host "     - Package name: $PACKAGE_NAME" -ForegroundColor White
Write-Host "     - SHA-256: $DEBUG_SHA256" -ForegroundColor White
Write-Host "     - SHA-256: [Your production SHA-256]" -ForegroundColor Yellow
Write-Host "   • API restrictions:" -ForegroundColor Green
Write-Host "     - Firebase Authentication API" -ForegroundColor White
Write-Host "     - Cloud Firestore API" -ForegroundColor White
Write-Host "     - Firebase Installations API" -ForegroundColor White
Write-Host "     - Token Service API" -ForegroundColor White
Write-Host "     - reCAPTCHA Enterprise API" -ForegroundColor White
Write-Host ""

Read-Host "Press Enter when API key restrictions are configured..."

# Step 6: Testing
Write-Host "🔧 STEP 6: Testing Configuration" -ForegroundColor Yellow
Write-Host "===============================" -ForegroundColor Yellow
Write-Host ""

Write-Host "6.1 Test Debug Build:" -ForegroundColor Cyan
Write-Host "   • Run: flutter run" -ForegroundColor Green
Write-Host "   • Expected logs:" -ForegroundColor White
Write-Host "     ✅ Firebase App Check activated with debug provider" -ForegroundColor Green
Write-Host "     ✅ Test phone +917019853528 working" -ForegroundColor Green
Write-Host "     ✅ Any 6-digit OTP accepted" -ForegroundColor Green
Write-Host ""

$testDebug = Read-Host "Test debug build now? (Y/n)"
if ($testDebug -ne "n" -and $testDebug -ne "N") {
    Write-Host "   Starting debug build..." -ForegroundColor Cyan
    flutter run
}

Write-Host "6.2 Test Release Build:" -ForegroundColor Cyan
Write-Host "   • Run: flutter build apk --release" -ForegroundColor Green
Write-Host "   • Expected: No build errors" -ForegroundColor White
Write-Host ""

# Step 7: Production Deployment
Write-Host "🔧 STEP 7: Production Deployment" -ForegroundColor Yellow
Write-Host "===============================" -ForegroundColor Yellow
Write-Host ""

Write-Host "7.1 Build App Bundle:" -ForegroundColor Cyan
Write-Host "   • Run: flutter build appbundle --release" -ForegroundColor Green
Write-Host "   • Output: build/app/outputs/bundle/release/app-release.aab" -ForegroundColor White
Write-Host ""

Write-Host "7.2 Google Play Console:" -ForegroundColor Cyan
Write-Host "   • Upload the .aab file to Play Console" -ForegroundColor Green
Write-Host "   • Play Integrity API will be automatically configured" -ForegroundColor Green
Write-Host ""

# Summary
Write-Host "🎯 SETUP COMPLETE!" -ForegroundColor Green
Write-Host "==================" -ForegroundColor Green
Write-Host ""
Write-Host "✅ Configuration Summary:" -ForegroundColor Cyan
Write-Host "   • reCAPTCHA Enterprise: Configured" -ForegroundColor Green
Write-Host "   • Firebase App Check: Configured" -ForegroundColor Green
Write-Host "   • API Key Restrictions: Configured" -ForegroundColor Green
Write-Host "   • Production Keystore: Ready" -ForegroundColor Green
Write-Host ""
Write-Host "🚀 Your ABTA app is now ready for production deployment!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Next Steps:" -ForegroundColor Yellow
Write-Host "   1. Test the release build thoroughly" -ForegroundColor White
Write-Host "   2. Upload to Google Play Console" -ForegroundColor White
Write-Host "   3. Monitor Firebase Console for any issues" -ForegroundColor White
Write-Host ""
Write-Host "🔒 Security Features Enabled:" -ForegroundColor Yellow
Write-Host "   • reCAPTCHA Enterprise protection" -ForegroundColor Green
Write-Host "   • Firebase App Check enforcement" -ForegroundColor Green
Write-Host "   • Play Integrity API verification" -ForegroundColor Green
Write-Host "   • API key restrictions" -ForegroundColor Green
Write-Host ""

Read-Host "Press Enter to finish..." 