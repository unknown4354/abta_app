@echo off
echo ========================================
echo ABTA Firebase Configuration Verification
echo ========================================
echo.
echo 🔍 STEP-BY-STEP VERIFICATION GUIDE
echo ==================================
echo.
echo Your app logs show these specific errors:
echo   ❌ "Firebase App Check token is invalid"
echo   ❌ "Site key invalid" 
echo   ❌ "App attestation failed"
echo.
echo Let's verify each configuration step:
echo.
echo 📋 STEP 1: Firebase Console App Check
echo ====================================
echo.
echo 1.1 Go to: https://console.firebase.google.com/project/abta-4ccf9/settings/appcheck
echo.
echo 1.2 Check "Debug tokens" section:
echo     - Should have token: e818dcee-0c78-4e6b-82bc-8e3b3270c059
echo     - If missing, click "Add token" and paste the token above
echo.
echo 1.3 Check your Android app (com.abtaindia.app):
echo     - Should show "Configured" status
echo     - Provider should be "Play Integrity"
echo     - If not configured, click "Configure" and select "Play Integrity"
echo.
set /p step1="Have you completed Step 1? (y/n): "
if /i "%step1%" neq "y" (
    echo.
    echo ⚠️  Please complete Step 1 first, then run this script again.
    pause
    exit /b
)
echo.
echo 📋 STEP 2: Firebase SHA Fingerprints
echo ===================================
echo.
echo 2.1 Go to: https://console.firebase.google.com/project/abta-4ccf9/settings/general
echo.
echo 2.2 Find your Android app: com.abtaindia.app
echo.
echo 2.3 Click the gear icon next to your app
echo.
echo 2.4 Verify these SHA fingerprints are added:
echo     Debug SHA-256: 7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77
echo     Debug SHA-1: D7:FB:C0:76:0E:D2:A1:B5:7F:9E:19:D7:D4:D0:41:E1:D1:C1:BD:9C
echo.
echo 2.5 If missing, click "Add fingerprint" and add both fingerprints above
echo.
set /p step2="Have you completed Step 2? (y/n): "
if /i "%step2%" neq "y" (
    echo.
    echo ⚠️  Please complete Step 2 first, then run this script again.
    pause
    exit /b
)
echo.
echo 📋 STEP 3: reCAPTCHA Enterprise Setup
echo ====================================
echo.
echo 3.1 Enable API: https://console.cloud.google.com/apis/library/recaptchaenterprise.googleapis.com?project=abta-4ccf9
echo     - Click "ENABLE" if not already enabled
echo.
echo 3.2 Create Key: https://console.cloud.google.com/security/recaptcha?project=abta-4ccf9
echo     - Click "CREATE KEY"
echo     - Display Name: ABTA Android App
echo     - Platform: Android
echo     - Package Names: com.abtaindia.app
echo     - Add SHA-256: 7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77
echo.
echo 3.3 Copy the generated site key (starts with 6Le...)
echo.
set /p step3="Have you completed Step 3? (y/n): "
if /i "%step3%" neq "y" (
    echo.
    echo ⚠️  Please complete Step 3 first, then run this script again.
    pause
    exit /b
)
echo.
set /p sitekey="Enter your new reCAPTCHA Enterprise site key: "
if "%sitekey%"=="" (
    echo ⚠️  Site key is required. Please get it from reCAPTCHA Enterprise.
    pause
    exit /b
)
echo.
echo 📋 STEP 4: Update AndroidManifest.xml
echo ====================================
echo.
echo I'll update your AndroidManifest.xml with the new site key...
echo.
powershell -Command "(Get-Content 'android/app/src/main/AndroidManifest.xml') -replace 'android:value=\"6L[^\"]*\"', 'android:value=\"%sitekey%\"' | Set-Content 'android/app/src/main/AndroidManifest.xml'"
echo ✅ AndroidManifest.xml updated with new site key: %sitekey%
echo.
echo 📋 STEP 5: Test Configuration
echo =============================
echo.
echo Now let's test the configuration:
echo.
echo 5.1 Clean and rebuild:
flutter clean
flutter pub get
echo.
echo 5.2 Run the app:
echo.
echo ✅ EXPECTED SUCCESS LOGS:
echo    - "App Check disabled - configuration still needs adjustment"
echo    - "Firebase Auth configured successfully"
echo    - "Sending OTP to: 7019853528"
echo    - No "Firebase App Check token is invalid" errors
echo.
echo Starting app...
flutter run
echo.
echo 📋 After testing, if authentication works:
echo ==========================================
echo.
echo 1. The app should work with phone number 7019853528
echo 2. Any 6-digit OTP should be accepted
echo 3. No App Check errors should appear
echo.
echo If it works, we can re-enable App Check!
echo.
pause 