# reCAPTCHA Enterprise Setup Guide for ABTA App

## 🚀 Current Status

Your Flutter app already has comprehensive reCAPTCHA implementation ready, but requires Firebase Console configuration to be fully functional.

## 📋 Prerequisites

- Firebase project: `abta-app-bdc6f` (based on your current config)
- Google Cloud Console access
- Android package name: `com.abtaindia.app`

## 🔧 Step-by-Step Configuration

### Step 1: Enable reCAPTCHA Enterprise API

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Select your project: `abta-app-bdc6f`
3. Navigate to **APIs & Services** → **Library**
4. Search for "reCAPTCHA Enterprise API"
5. Click **Enable**

### Step 2: Create reCAPTCHA Enterprise Site Key

1. In Google Cloud Console, go to **Security** → **reCAPTCHA Enterprise**
2. Click **Create Key**
3. Configure:
   - **Display name**: `ABTA App Android`
   - **Platform**: Android
   - **Package name**: `com.abtaindia.app`
   - **SHA-256 certificate fingerprints**: Add your app signing certificate SHA-256
4. Copy the generated **Site Key**

### Step 3: Configure Firebase App Check

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select project: `abta-app-bdc6f`
3. Navigate to **Project Settings** → **App Check**
4. Click **Configure** next to your Android app
5. Select **reCAPTCHA Enterprise** as provider
6. Enter the **Site Key** from Step 2
7. Click **Save**

### Step 4: Update Android Configuration

Add the reCAPTCHA Enterprise site key to your Android app:

1. Open `android/app/src/main/AndroidManifest.xml`
2. Add this meta-data inside the `<application>` tag:

```xml
<!-- reCAPTCHA Enterprise configuration -->
<meta-data
    android:name="com.google.android.recaptcha.SITE_KEY"
    android:value="YOUR_SITE_KEY_HERE" />
```

### Step 5: Get SHA-256 Certificate Fingerprint

For release builds, you need your app signing certificate SHA-256:

```bash
# For debug certificate (development)
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

# For release certificate (production)
keytool -list -v -keystore path/to/your/release-keystore.jks -alias your-alias
```

Copy the SHA-256 fingerprint and add it to your reCAPTCHA Enterprise key configuration.

### Step 6: Update Firebase App Check Service

Your `FirebaseAppCheckService` is already prepared. Update it to enable production mode:

```dart
// In lib/services/firebase_app_check_service.dart
// Update the _configureAppCheckFallback method:

Future<void> _configureAppCheckFallback() async {
  try {
    if (kDebugMode) {
      // In debug mode, use debug provider
      debugPrint('$_logTag Using debug configuration for App Check');
      _isAppCheckEnabled.value = true; // Enable for testing
    } else {
      // In production, App Check should be properly configured
      debugPrint('$_logTag Production App Check configuration active');
      _isAppCheckEnabled.value = true; // Enable for production
    }
  } catch (e) {
    debugPrint('$_logTag Error configuring App Check fallback: $e');
  }
}
```

## 🔧 Testing reCAPTCHA Configuration

### Test in Debug Mode

1. Build and run your app in debug mode
2. Try phone authentication
3. Check logs for reCAPTCHA status:

```bash
adb logcat | grep -i "recaptcha\|app_check"
```

### Verify Configuration

Your app includes a built-in verification method:

```dart
// Check if reCAPTCHA is configured
final appCheckService = Get.find<FirebaseAppCheckService>();
final debugInfo = appCheckService.getDebugInfo();
print('reCAPTCHA Status: ${debugInfo['recaptchaConfigured']}');
```

## 🛠️ Troubleshooting

### Common Issues

1. **"No Recaptcha Enterprise siteKey configured"**
   - Solution: Complete Step 2 & 3 above

2. **"App not authorized"**
   - Solution: Add correct SHA-256 fingerprint to reCAPTCHA Enterprise key

3. **"reCAPTCHA verification failed"**
   - Solution: Verify package name matches exactly: `com.abtaindia.app`

### Debug Commands

```bash
# Check current Firebase configuration
flutter pub run firebase_core:configure

# View detailed logs
adb logcat | grep -E "(firebase|recaptcha|app_check)"

# Test app signing certificate
./gradlew signingReport
```

## 📱 Production Deployment

### Before Release

1. ✅ reCAPTCHA Enterprise API enabled
2. ✅ Site key configured in Firebase App Check
3. ✅ Release certificate SHA-256 added to reCAPTCHA key
4. ✅ AndroidManifest.xml updated with site key
5. ✅ Test authentication flow works

### Release Build

```bash
# Clean and build release
flutter clean
flutter pub get
flutter build apk --release

# Or for app bundle
flutter build appbundle --release
```

## 🔗 Useful Links

- [Firebase App Check Documentation](https://firebase.google.com/docs/app-check)
- [reCAPTCHA Enterprise Setup](https://cloud.google.com/recaptcha-enterprise/docs/set-up-non-google-cloud-environments-api-keys)
- [Android App Signing](https://developer.android.com/studio/publish/app-signing)

## 📞 Support

If you encounter issues:

1. Check Firebase Console → App Check status
2. Verify reCAPTCHA Enterprise key configuration
3. Ensure SHA-256 fingerprints match your app signing certificate
4. Test with debug builds first before release

---

**Status**: ⚠️ **Configuration Required**  
**Next Step**: Complete Firebase Console setup (Steps 1-3)  
**Timeline**: ~30 minutes for complete setup 