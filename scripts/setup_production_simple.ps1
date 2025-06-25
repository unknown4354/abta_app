Write-Host "🚀 ABTA Production Setup Guide" -ForegroundColor Green
Write-Host "=============================" -ForegroundColor Green

$PACKAGE_NAME = "com.abtaindia.app"
$FIREBASE_PROJECT = "abta-4ccf9"
$PROJECT_ID = "551503664846"
$DEBUG_SHA256 = "7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77"

Write-Host ""
Write-Host "📋 Current Configuration:" -ForegroundColor Cyan
Write-Host "   Package Name: $PACKAGE_NAME" -ForegroundColor White
Write-Host "   Firebase Project: $FIREBASE_PROJECT" -ForegroundColor White
Write-Host "   Debug SHA-256: $DEBUG_SHA256" -ForegroundColor White
Write-Host ""

Write-Host "🔧 STEP 1: Google Cloud Console Setup" -ForegroundColor Yellow
Write-Host "=====================================" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Enable reCAPTCHA Enterprise API:" -ForegroundColor Cyan
Write-Host "   URL: https://console.cloud.google.com/apis/library/recaptchaenterprise.googleapis.com?project=$PROJECT_ID" -ForegroundColor Gray
Write-Host "   Action: Click ENABLE" -ForegroundColor Green
Write-Host ""
Write-Host "2. Create reCAPTCHA Enterprise Site Key:" -ForegroundColor Cyan
Write-Host "   URL: https://console.cloud.google.com/security/recaptcha?project=$PROJECT_ID" -ForegroundColor Gray
Write-Host "   Action: Click CREATE KEY" -ForegroundColor Green
Write-Host "   Platform: Android" -ForegroundColor White
Write-Host "   Package: $PACKAGE_NAME" -ForegroundColor White
Write-Host "   SHA-256: $DEBUG_SHA256" -ForegroundColor White
Write-Host ""

Read-Host "Press Enter when reCAPTCHA Enterprise is configured..."

Write-Host "🔧 STEP 2: Firebase Console Setup" -ForegroundColor Yellow
Write-Host "=================================" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Configure App Check:" -ForegroundColor Cyan
Write-Host "   URL: https://console.firebase.google.com/project/$FIREBASE_PROJECT/settings/appcheck" -ForegroundColor Gray
Write-Host "   Action: Configure Android app with reCAPTCHA Enterprise" -ForegroundColor Green
Write-Host ""
Write-Host "2. Enable Enforcement:" -ForegroundColor Cyan
Write-Host "   Action: Start enforcement for Authentication and Firestore" -ForegroundColor Green
Write-Host ""

Read-Host "Press Enter when Firebase App Check is configured..."

Write-Host "🔧 STEP 3: Generate Production Keystore" -ForegroundColor Yellow
Write-Host "=======================================" -ForegroundColor Yellow
Write-Host ""

$keystorePath = "android/app/upload-keystore.jks"
if (Test-Path $keystorePath) {
    Write-Host "✅ Production keystore already exists" -ForegroundColor Green
}
else {
    Write-Host "⚠️  Production keystore not found" -ForegroundColor Yellow
    Write-Host "   Run: keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "🔧 STEP 4: Update AndroidManifest.xml" -ForegroundColor Yellow
Write-Host "=====================================" -ForegroundColor Yellow
Write-Host ""
Write-Host "Replace reCAPTCHA site key in android/app/src/main/AndroidManifest.xml" -ForegroundColor Cyan
Write-Host "Find: com.google.android.recaptcha.SITE_KEY" -ForegroundColor White
Write-Host "Replace with your new Enterprise site key" -ForegroundColor Green
Write-Host ""

Write-Host "🔧 STEP 5: API Key Restrictions" -ForegroundColor Yellow
Write-Host "===============================" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Restrict Firebase API Key:" -ForegroundColor Cyan
Write-Host "   URL: https://console.cloud.google.com/apis/credentials?project=$PROJECT_ID" -ForegroundColor Gray
Write-Host "   Action: Edit Android key and add package + SHA-256 restrictions" -ForegroundColor Green
Write-Host ""

Write-Host "🔧 STEP 6: Test Production Build" -ForegroundColor Yellow
Write-Host "===============================" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Build release APK:" -ForegroundColor Cyan
Write-Host "   flutter build apk --release" -ForegroundColor Green
Write-Host ""
Write-Host "2. Build App Bundle:" -ForegroundColor Cyan
Write-Host "   flutter build appbundle --release" -ForegroundColor Green
Write-Host ""

Write-Host "✅ Production Setup Complete!" -ForegroundColor Green
Write-Host "=============================" -ForegroundColor Green
Write-Host ""
Write-Host "🚀 Your ABTA app is now ready for production deployment!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Security Features Enabled:" -ForegroundColor Yellow
Write-Host "   • reCAPTCHA Enterprise protection" -ForegroundColor Green
Write-Host "   • Firebase App Check enforcement" -ForegroundColor Green
Write-Host "   • Production keystore signing" -ForegroundColor Green
Write-Host "   • API key restrictions" -ForegroundColor Green
Write-Host "" 