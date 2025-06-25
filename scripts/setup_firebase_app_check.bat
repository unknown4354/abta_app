@echo off
echo ========================================
echo ABTA App - Firebase App Check Setup
echo ========================================
echo.
echo 🔐 PRODUCTION CERTIFICATE INFORMATION
echo =====================================
echo.
echo Package Name: com.abtaindia.app
echo SHA-256 Fingerprint: D4:9C:05:84:B4:DA:5F:BE:23:0D:D8:B6:A2:16:B6:3B:AD:79:C6:BF:6C:BB:F1:5E:C0:1C:F7:CD:7F:0F:66:C3
echo.
echo 📋 FIREBASE CONSOLE SETUP STEPS:
echo =================================
echo.
echo 1. Go to Firebase Console: https://console.firebase.google.com
echo 2. Select your project: abta-4ccf9
echo 3. Navigate to: Project Settings ^> App Check
echo 4. Find "Android Apps" section
echo 5. Click "Manage" next to "com.abtaindia.app"
echo 6. Click "Add fingerprint" or "Play Integrity"
echo 7. Add this SHA-256 fingerprint:
echo    D4:9C:05:84:B4:DA:5F:BE:23:0D:D8:B6:A2:16:B6:3B:AD:79:C6:BF:6C:BB:F1:5E:C0:1C:F7:CD:7F:0F:66:C3
echo 8. Save the configuration
echo.
echo ⚡ IMPORTANT NOTES:
echo ==================
echo.
echo - This certificate is for PRODUCTION builds only
echo - Debug builds use a different debug certificate
echo - App Check will block requests until certificate is registered
echo - Registration may take 15-30 minutes to propagate
echo.
echo 🚀 After registration, rebuild the app with:
echo   flutter build apk --release --target-platform=android-arm64
echo.
pause 