@echo off
echo ==========================================
echo    ABTA Play Integrity Authentication Fix
echo ==========================================
echo.

cd /d "C:\Users\games\Documents\job sim\abta\abta_app"

echo 🎯 DIAGNOSIS: Your app is blocked because Play Integrity API
echo    requires the app to be published on Google Play Store.
echo.

echo 💡 SOLUTION: We've temporarily switched to debug provider
echo    in your main.dart for production builds.
echo.

echo 📋 What was changed:
echo    ✅ Production now uses AndroidProvider.debug (temporary)
echo    ✅ This bypasses Play Integrity API requirement
echo    ✅ App will work immediately after rebuild
echo.

echo 🔧 Step 1: Add Debug Token to Firebase Console
echo.
echo    1. Go to: https://console.firebase.google.com/project/abta-4ccf9/settings/appcheck
echo    2. Find "Debug tokens" section
echo    3. Add this token: 46f5e287-f082-43f4-9784-228bb0c2686b
echo    4. Click "Add Token"
echo.

echo 🔧 Step 2: Clean and Rebuild
echo.
flutter clean
flutter pub get

echo.
echo 🚀 Step 3: Test Your App
echo.
echo Build release version:
flutter build apk --release

echo.
echo 📱 Expected Results:
echo    ✅ No "client application blocked" errors
echo    ✅ Logs show: "App Check activated with debug provider"
echo    ✅ Phone authentication works with +917019853528
echo.

echo 📅 Future Steps (when ready for production):
echo    1. Publish app on Google Play Store
echo    2. Change main.dart back to AndroidProvider.playIntegrity
echo    3. Remove debug token from Firebase Console
echo.

echo ⚠️  Security Note:
echo    Debug provider is safe for development/testing but should
echo    be changed to Play Integrity when app goes to production.
echo.

pause 