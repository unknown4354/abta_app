@echo off
echo.
echo 🔐 Getting Android Debug Certificates for Firebase...
echo =================================================
echo.

set KEYSTORE=%USERPROFILE%\.android\debug.keystore

if exist "%KEYSTORE%" (
    echo ✅ Debug keystore found
    echo.
    echo 🔑 Extracting certificates...
    echo.
    
    keytool -list -v -keystore "%KEYSTORE%" -alias androiddebugkey -storepass android -keypass android > temp_certs.txt 2>&1
    
    echo 📋 DEBUG CERTIFICATES FOR FIREBASE:
    echo ===================================
    echo.
    
    findstr "SHA1:" temp_certs.txt
    findstr "SHA256:" temp_certs.txt
    
    echo.
    echo 🔧 NEXT STEPS:
    echo 1. Go to Firebase Console:
    echo    https://console.firebase.google.com/project/abta-4ccf9/settings/general
    echo 2. Click on your Android app (com.abtaindia.app)
    echo 3. Click 'Add fingerprint'
    echo 4. Add both SHA-1 and SHA-256 values above
    echo.
    echo 5. Add App Check debug token:
    echo    Token: fa06e964-dc2f-41d9-a62f-6f5f86fbebb5
    echo    Location: Firebase Console -^> App Check -^> Apps -^> Your App
    echo.
    
    del temp_certs.txt
    
) else (
    echo ❌ Debug keystore not found at: %KEYSTORE%
    echo.
    echo 🔧 To create a debug keystore, run: flutter run
    echo This will automatically create the debug keystore on first run.
)

echo.
pause 