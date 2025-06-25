@echo off
echo 🔧 ABTA Authentication Test with Temporary Fix
echo ===============================================
echo.
echo This script will run the app with temporary authentication bypass
echo to avoid Firebase rate limiting and package name issues.
echo.
echo 📱 Test Instructions:
echo 1. Enter phone number: 7019853528 (or any valid number)
echo 2. Use any 6-digit OTP code (e.g., 123456)
echo 3. The app will bypass Firebase and create a test user
echo.
echo ⚠️  This is for development testing only!
echo.
pause
echo.
echo 🚀 Starting Flutter app with debug mode...
flutter run --debug --dart-define=USE_TEMP_AUTH_FIX=true

pause 