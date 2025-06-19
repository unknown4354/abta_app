@echo off
echo Getting Debug Certificate SHA-1 for Firebase...
echo.

REM Check if debug keystore exists
if not exist "%USERPROFILE%\.android\debug.keystore" (
    echo Debug keystore not found at %USERPROFILE%\.android\debug.keystore
    echo Please run your app once in debug mode to generate it.
    pause
    exit /b 1
)

echo Debug keystore found. Getting SHA-1 fingerprint...
echo.

keytool -list -v -alias androiddebugkey -keystore "%USERPROFILE%\.android\debug.keystore" -storepass android -keypass android | findstr /C:"SHA1:"

echo.
echo Copy the SHA1 fingerprint above and add it to Firebase Console:
echo 1. Go to Firebase Console
echo 2. Project Settings ^> General
echo 3. Under "Your apps" ^> Android app
echo 4. Click "Add fingerprint"
echo 5. Paste the SHA1 value
echo 6. Download updated google-services.json
echo 7. Replace android/app/google-services.json
echo.
pause 