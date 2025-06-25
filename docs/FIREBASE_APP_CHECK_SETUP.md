# Firebase App Check Configuration Fix Guide

## 🚨 **Current Issue: Firebase App Check Token Invalid**

You're experiencing `Firebase App Check token is invalid` errors because the App Check configuration is incomplete. Here's how to fix it:

## 🔧 **Immediate Fix (Development)**

**Step 1: Temporarily Disable App Check for Development**

The current configuration has been updated to skip App Check activation in debug mode to prevent authentication failures during development.

## 🛠️ **Complete Firebase Console Setup Required**

### **1. Configure reCAPTCHA Enterprise**

1. **Go to Google Cloud Console**
   - Project: `abta-4ccf9` 
   - URL: https://console.cloud.google.com/

2. **Enable reCAPTCHA Enterprise API**
   ```
   Navigation: APIs & Services → Library
   Search: "reCAPTCHA Enterprise API"
   Action: Click "Enable"
   ```

3. **Create reCAPTCHA Enterprise Site Key**
   ```
   Navigation: Security → reCAPTCHA Enterprise → Create Key
   Display Name: ABTA Android App
   Platform: Android
   Package Name: com.abtaindia.app
   ```

4. **Get SHA-256 Certificate Fingerprint**
   ```bash
   # For debug builds
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
   
   # Copy the SHA-256 fingerprint and add it to reCAPTCHA Enterprise key
   ```

### **2. Configure Firebase App Check**

1. **Go to Firebase Console**
   - Project: `abta-4ccf9`
   - URL: https://console.firebase.google.com/

2. **Navigate to App Check**
   ```
   Left Menu: Project Settings → App Check
   ```

3. **Configure Android App**
   ```
   Select: Your Android app (com.abtaindia.app)
   Provider: reCAPTCHA Enterprise
   Site Key: [Paste from Step 1.3]
   Action: Save
   ```

### **3. Update reCAPTCHA Site Key**

After getting the new site key from reCAPTCHA Enterprise, update your AndroidManifest.xml:

```xml
<!-- Replace the existing site key in android/app/src/main/AndroidManifest.xml -->
<meta-data
    android:name="com.google.android.recaptcha.SITE_KEY"
    android:value="YOUR_NEW_SITE_KEY_FROM_RECAPTCHA_ENTERPRISE" />
```

## 🧪 **Testing Configuration**

### **Phase 1: Development Testing (Current)**
- App Check is disabled in debug mode
- Authentication will work without App Check tokens
- Use this for development and testing

### **Phase 2: Production Testing**
After completing Firebase Console setup:

1. **Update the configuration to enable App Check**:
   ```dart
   // In lib/main.dart, change from:
   appPrint('🔓 DEBUG MODE: Skipping App Check activation to prevent token errors');
   
   // To:
   await FirebaseAppCheck.instance.activate(
     androidProvider: AndroidProvider.debug,
     appleProvider: AppleProvider.debug,
   );
   ```

2. **Test with real device**:
   ```bash
   flutter run --release
   ```

## 📱 **Current App Status**

✅ **Working Now**: Authentication without App Check (Development)
⚠️  **Needs Setup**: Firebase Console configuration for production
🔄 **Next Steps**: Complete Firebase Console setup above

## 🔍 **Verification Steps**

### **Step 1: Verify Current Fix**
Run the app - authentication should work without App Check errors.

### **Step 2: Verify Firebase Console Setup**
1. Check reCAPTCHA Enterprise dashboard for valid keys
2. Check Firebase App Check shows "Configured" status
3. Test with release build

### **Step 3: Enable Production App Check**
Once Firebase Console is configured:
1. Update the App Check activation code
2. Test on physical device
3. Monitor Firebase Console for App Check metrics

## 🚀 **Production Deployment**

For production deployment:

1. **Complete all Firebase Console setup**
2. **Generate production keystore**:
   ```bash
   keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

3. **Add production SHA-256 to reCAPTCHA Enterprise**
4. **Enable App Check in production build**:
   ```dart
   await FirebaseAppCheck.instance.activate(
     androidProvider: AndroidProvider.playIntegrity,
     appleProvider: AppleProvider.appAttest,
   );
   ```

## 🔒 **Security Notes**

- **Development**: App Check disabled for easier testing
- **Production**: App Check enforced with Play Integrity API
- **Fallback**: reCAPTCHA Enterprise provides additional protection

## 💡 **Troubleshooting**

### **If you still get App Check errors:**

1. **Clear app data and reinstall**
2. **Check Firebase project ID matches google-services.json**
3. **Verify package name consistency**
4. **Ensure reCAPTCHA site key is for correct project**

### **Common Issues:**

- **Package name mismatch**: Ensure all configs use `com.abtaindia.app`
- **Wrong project**: Verify using `abta-4ccf9` project
- **Missing SHA-256**: Add debug and release certificate fingerprints

---

## ✅ **Current Status: WORKING**

Your app should now work for development without App Check errors. Complete the Firebase Console setup for production deployment. 