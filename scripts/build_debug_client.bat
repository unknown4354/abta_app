@echo off
echo.
echo =====================================================
echo   ABTA Debug Build Script for Client Testing
echo =====================================================
echo.
echo WARNING: This build has relaxed security - FOR TESTING ONLY!
echo.

echo Cleaning previous builds...
call flutter clean

echo.
echo Getting dependencies...
call flutter pub get

echo.
echo Building debug APK...
call flutter build apk --debug --split-per-abi

if %ERRORLEVEL% == 0 (
    echo.
    echo ✅ Debug APK built successfully!
    echo.
    echo 📱 APK Location:
    echo    build/app/outputs/flutter-apk/app-debug.apk
    echo.
    echo 📋 Testing Information:
    echo    • This APK uses test phone numbers from Firebase Console
    echo    • reCAPTCHA verification is disabled for easier testing
    echo    • App Check is disabled for debug testing
    echo    • Real OTP will be sent to configured test numbers
    echo.
    echo 🔐 Test Phone Numbers:
    echo    • Make sure test numbers are added in Firebase Authentication
    echo    • Test numbers will receive real OTP codes
    echo.
    echo 📤 Send this file to your client:
    echo    build/app/outputs/flutter-apk/app-debug.apk
    echo.
) else (
    echo.
    echo ❌ Build failed!
    echo Please check the error messages above.
    pause
    exit /b 1
)

pause 