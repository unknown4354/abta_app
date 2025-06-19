@echo off
echo.
echo ====================================
echo    ABTA App Build with reCAPTCHA Options
echo ====================================
echo.

:MENU
echo Select build configuration:
echo.
echo [1] Debug Build (reCAPTCHA bypass ENABLED)
echo [2] Release Build (reCAPTCHA bypass DISABLED)
echo [3] Release Build with reCAPTCHA bypass ENABLED
echo [4] Development Build (bypass ENABLED)
echo [5] Staging Build (bypass DISABLED)
echo [6] Show current reCAPTCHA status
echo [7] Clean and rebuild
echo [8] Exit
echo.
set /p choice="Enter your choice (1-8): "

if "%choice%"=="1" goto DEBUG_BUILD
if "%choice%"=="2" goto RELEASE_BUILD
if "%choice%"=="3" goto RELEASE_BUILD_BYPASS
if "%choice%"=="4" goto DEVELOPMENT_BUILD
if "%choice%"=="5" goto STAGING_BUILD
if "%choice%"=="6" goto SHOW_STATUS
if "%choice%"=="7" goto CLEAN_BUILD
if "%choice%"=="8" goto EXIT
goto INVALID

:DEBUG_BUILD
echo.
echo Building Debug APK with reCAPTCHA bypass ENABLED...
flutter build apk --debug
echo.
echo ✅ Debug build completed!
echo ✅ reCAPTCHA bypass: ENABLED
echo ✅ Use test numbers: 9876543210 → OTP: 123456
goto MENU

:RELEASE_BUILD
echo.
echo Building Release APK with reCAPTCHA bypass DISABLED...
flutter build apk --release
echo.
echo ✅ Release build completed!
echo 🔒 reCAPTCHA bypass: DISABLED
echo 🔒 Production security enabled
goto MENU

:RELEASE_BUILD_BYPASS
echo.
echo Building Release APK with reCAPTCHA bypass ENABLED...
flutter build apk --release --dart-define=BYPASS_RECAPTCHA=true
echo.
echo ✅ Release build with bypass completed!
echo ⚠️  reCAPTCHA bypass: ENABLED (USE WITH CAUTION)
echo ✅ Use test numbers: 9876543210 → OTP: 123456
goto MENU

:DEVELOPMENT_BUILD
echo.
echo Building Development APK...
flutter build apk --flavor development
echo.
echo ✅ Development build completed!
echo ✅ reCAPTCHA bypass: ENABLED
echo ✅ Use test numbers: 9876543210 → OTP: 123456
goto MENU

:STAGING_BUILD
echo.
echo Building Staging APK...
flutter build apk --flavor staging
echo.
echo ✅ Staging build completed!
echo 🔒 reCAPTCHA bypass: DISABLED
echo 🔒 Production-like environment
goto MENU

:SHOW_STATUS
echo.
echo ====================================
echo    Current Configuration Status
echo ====================================
echo.
echo Test Phone Numbers:
echo 📱 9876543210 → OTP: 123456
echo 📱 8765432109 → OTP: 654321
echo 📱 7654321098 → OTP: 111111
echo 📱 6543210987 → OTP: 222222
echo 📱 5432109876 → OTP: 333333
echo.
echo Build Configurations:
echo • Debug: reCAPTCHA bypass ENABLED
echo • Release: reCAPTCHA bypass DISABLED
echo • Development: reCAPTCHA bypass ENABLED
echo • Staging: reCAPTCHA bypass DISABLED
echo.
goto MENU

:CLEAN_BUILD
echo.
echo Cleaning project...
flutter clean
echo Installing dependencies...
flutter pub get
echo.
echo ✅ Project cleaned and dependencies installed!
goto MENU

:INVALID
echo.
echo ❌ Invalid choice. Please select 1-8.
goto MENU

:EXIT
echo.
echo Thanks for using ABTA Build Script! ��
echo.
pause
exit 