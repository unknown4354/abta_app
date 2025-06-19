@echo off
echo ===============================================
echo         Android Issues Quick Fix Script
echo ===============================================
echo.

echo 1. Checking ADB connection...
adb devices
echo.

echo 2. Clearing app data to reset Firebase rate limiting...
adb shell pm clear com.abtaindia.app
echo App data cleared successfully!
echo.

echo 3. Cleaning Flutter build cache...
flutter clean
echo.

echo 4. Getting dependencies...
flutter pub get
echo.

echo 5. Available devices:
flutter devices
echo.

echo ===============================================
echo Next Steps:
echo 1. Wait 30 minutes for rate limit reset (or use different device)
echo 2. Test on physical device: flutter run -d [device-id]
echo 3. Or test web version: flutter run -d chrome
echo 4. Monitor performance: flutter run --observatory-port=8888
echo ===============================================
echo.

pause 