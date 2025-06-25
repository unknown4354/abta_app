@echo off
echo ======================================
echo    ABTA Production Authentication Fix
echo ======================================
echo.

cd /d "C:\Users\games\Documents\job sim\abta\abta_app"

echo 🔧 Step 1: Getting Production SHA Fingerprints...
echo.

cd android
echo Debug SHA-256:
echo 7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77
echo.

echo 📋 Step 2: Firebase Console Configuration Required...
echo.
echo ⚠️  MANUAL STEP: Go to Firebase Console and configure:
echo.
echo 🔥 Firebase Console: https://console.firebase.google.com/project/abta-4ccf9
echo.
echo A. Add SHA-256 Fingerprint to Firebase:
echo    1. Go to Project Settings ^> General
echo    2. Find your Android app: com.abtaindia.app
echo    3. Click "Add fingerprint"
echo    4. Add this SHA-256:
echo       7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77
echo.
echo B. Configure Firebase App Check:
echo    1. Go to App Check section
echo    2. Find Android app: com.abtaindia.app
echo    3. Click "Configure"
echo    4. Choose "reCAPTCHA Enterprise"
echo    5. Click "Save"
echo.

echo ☁️  Step 3: Google Cloud Console reCAPTCHA Setup...
echo.
echo 🔗 Google Cloud Console: https://console.cloud.google.com/security/recaptcha?project=abta-4ccf9
echo.
echo 1. Create/Edit reCAPTCHA Enterprise Key:
echo    - Display Name: ABTA Android App
echo    - Platform: Android
echo    - Package Names: com.abtaindia.app
echo    - SHA-256 Fingerprint: 7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77
echo.
echo 2. Copy the new Site Key that's generated
echo.

echo 📱 Step 4: Update AndroidManifest.xml...
echo.
echo Current reCAPTCHA Site Key: 6LekU2wrAAAAAAo4hc9m365StLupALFdoBYG4FhH
echo.
echo ⚠️  If you got a NEW site key from Step 3, update AndroidManifest.xml:
echo    File: android/app/src/main/AndroidManifest.xml
echo    Find: android:value="6LekU2wrAAAAAAo4hc9m365StLupALFdoBYG4FhH"
echo    Replace with your new site key
echo.

echo 🧹 Step 5: Clean and Rebuild...
echo.
cd ..
flutter clean
flutter pub get

echo.
echo 🚀 Step 6: Test the Fix...
echo.
echo Build and test your production app:
flutter build apk --release
echo.

echo ✅ Expected Success Indicators:
echo    - No "client application blocked" errors
echo    - Phone authentication works
echo    - No Firebase App Check errors
echo.

echo ❌ If Still Getting Errors:
echo    1. Verify SHA-256 fingerprint is added to Firebase Console
echo    2. Verify App Check is configured with reCAPTCHA Enterprise
echo    3. Verify reCAPTCHA Enterprise key includes your package name and SHA
echo    4. Wait 5-10 minutes for Firebase configuration to propagate
echo.

echo 📞 Test with phone: +917019853528
echo.

pause 