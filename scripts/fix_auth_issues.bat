@echo off
echo.
echo ==========================================
echo  ABTA Firebase Auth Issue Fix
echo ==========================================
echo.

echo [1/5] Cleaning Flutter build cache...
flutter clean

echo.
echo [2/5] Clearing app data from connected device...
adb shell pm clear com.abtaindia.app.debug
adb shell pm clear com.abtaindia.app

echo.
echo [3/5] Getting dependencies...
flutter pub get

echo.
echo [4/5] Building debug APK with fixes...
flutter build apk --debug

echo.
echo [5/5] Installing fixed app...
flutter install --debug

echo.
echo ==========================================
echo  QUICK TEST INSTRUCTIONS
echo ==========================================
echo.
echo Use these TEST PHONE NUMBERS to bypass rate limits:
echo   9876543210 → Use any 6-digit OTP (e.g., 123456)
echo   8765432109 → Use any 6-digit OTP (e.g., 654321)
echo   7654321098 → Use any 6-digit OTP (e.g., 111111)
echo.
echo For your actual number (7019853528):
echo   - Wait 30 minutes, OR
echo   - Use Firebase Console test numbers
echo.
echo ==========================================
echo  Firebase Console Setup (Optional)
echo ==========================================
echo.
echo 1. Go to: https://console.firebase.google.com
echo 2. Select project: abta-4ccf9
echo 3. Go to Authentication → Sign-in method
echo 4. Scroll to "Phone numbers for testing"
echo 5. Add: +917019853528 with OTP: 123456
echo.
echo ==========================================
echo  Done! You can now test the app.
echo ==========================================
pause 