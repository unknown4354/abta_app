@echo off
echo.
echo ==========================================
echo  Testing Authentication for 7019853528
echo ==========================================
echo.

echo [1/4] Clearing app data...
adb shell pm clear com.abtaindia.app.debug
adb shell pm clear com.abtaindia.app

echo.
echo [2/4] Building and installing debug app...
flutter build apk --debug
flutter install --debug

echo.
echo [3/4] Starting app with debug logging...
echo Starting adb logcat in background...
start "Debug Logs" cmd /k "adb logcat | findstr /i \"7019853528 firebase auth phone findUserByPhone\""

echo.
echo [4/4] Testing Instructions:
echo ==========================================
echo.
echo 1. Open the app on your device
echo 2. Enter phone number: 7019853528
echo 3. Use any 6-digit OTP (e.g., 123456)
echo 4. Watch the debug logs window for:
echo    ✅ "Found existing user by phone number"
echo    ❌ "No user found with phone number"
echo.
echo Expected Result: User should login (go to HOME)
echo Current Problem: User gets asked to register (goes to ROLE_SELECTION)
echo.
echo Debug Logs Window is now open - watch for authentication logs!
echo.
pause 