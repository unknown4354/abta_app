@echo off
echo ========================================
echo ABTA Firebase Authentication Fix Test
echo ========================================
echo.
echo 🔧 Testing Firebase Configuration Fix
echo ====================================
echo.
echo Package Name: com.abtaindia.app
echo Firebase Project: abta-4ccf9
echo Debug SHA-256: 7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77
echo App Check Debug Secret: e818dcee-0c78-4e6b-82bc-8e3b3270c059
echo.
echo 📋 BEFORE RUNNING THIS TEST:
echo ============================
echo.
echo 1. Add debug secret to Firebase Console App Check:
echo    URL: https://console.firebase.google.com/project/abta-4ccf9/settings/appcheck
echo    Token: e818dcee-0c78-4e6b-82bc-8e3b3270c059
echo.
echo 2. Add SHA-256 fingerprint to Firebase Console:
echo    URL: https://console.firebase.google.com/project/abta-4ccf9/settings/general
echo    SHA-256: 7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77
echo.
echo 3. Create reCAPTCHA Enterprise key:
echo    URL: https://console.cloud.google.com/security/recaptcha?project=abta-4ccf9
echo.
pause
echo.
echo 🚀 STEP 1: Cleaning project...
flutter clean
echo.
echo 🚀 STEP 2: Getting dependencies...
flutter pub get
echo.
echo 🚀 STEP 3: Running app for testing...
echo.
echo ✅ EXPECTED SUCCESS LOGS:
echo   - "TEMP: Skipped App Check - add debug secret to Firebase Console"
echo   - "Firebase Auth configured successfully"
echo   - "Sending OTP to: 7019853528"
echo   - "OTP sent successfully"
echo.
echo ❌ THESE ERRORS SHOULD BE GONE:
echo   - "Firebase App Check token is invalid"
echo   - "Site key invalid"
echo   - "Package name ^<empty^>"
echo.
echo Starting Flutter app...
flutter run
echo.
echo 📋 Test completed. Check the logs above for success/failure.
pause 