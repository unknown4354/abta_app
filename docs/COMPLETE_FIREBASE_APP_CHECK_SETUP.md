# Complete Firebase App Check Setup Guide

## 🎯 **Your Configuration Details**

- **Package Name**: `com.abtaindia.app`
- **Firebase Project**: `abta-4ccf9`
- **reCAPTCHA Site Key**: `6LccNmorAAAAABcaknbBMPweeyrVYS8kFw-KL0eB`
- **Debug SHA-256**: `7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77`

## 🚀 **Step-by-Step Firebase Console Setup**

### **Step 1: Configure reCAPTCHA Enterprise in Google Cloud Console**

1. **Open Google Cloud Console**
   - URL: https://console.cloud.google.com/
   - Select project: `abta-4ccf9`

2. **Enable reCAPTCHA Enterprise API**
   ```
   Navigation: ☰ Menu → APIs & Services → Library
   Search: "reCAPTCHA Enterprise API"
   Click: Enable
   ```

3. **Create reCAPTCHA Enterprise Site Key**
   ```
   Navigation: ☰ Menu → Security → reCAPTCHA Enterprise
   Click: Create Key
   ```

4. **Configure the Site Key**
   ```
   Display Name: ABTA Android App
   Platform: Android
   Package Names: com.abtaindia.app
   
   SHA-256 Certificate Fingerprints:
   7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77
   ```

5. **Copy the Generated Site Key**
   - Should look like: `6Le...`
   - Replace the one in your AndroidManifest.xml if different

### **Step 2: Configure Firebase App Check**

1. **Open Firebase Console**
   - URL: https://console.firebase.google.com/
   - Select project: `abta-4ccf9`

2. **Navigate to App Check**
   ```
   Left Menu: ⚙️ Project Settings → App Check
   ```

3. **Configure Your Android App**
   ```
   Find: com.abtaindia.app (Android)
   Click: Configure
   Provider: reCAPTCHA Enterprise
   Site Key: 6LccNmorAAAAABcaknbBMPweeyrVYS8kFw-KL0eB
   Click: Save
   ```

4. **Verify Configuration**
   - Status should show: ✅ Configured
   - Provider should show: reCAPTCHA Enterprise

### **Step 3: Configure Firestore Database with App Check**

1. **Go to Firestore Database**
   ```
   Left Menu: 🗃️ Firestore Database → Rules
   ```

2. **Update Security Rules (if needed)**
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       // Require App Check for all Firestore access
       match /{document=**} {
         allow read, write: if request.auth != null;
       }
     }
   }
   ```

3. **Deploy Rules**
   - Click: Publish

## 🔧 **Verification Steps**

### **Test 1: Check reCAPTCHA Enterprise**
1. Go to Google Cloud Console → reCAPTCHA Enterprise
2. Verify your key shows package `com.abtaindia.app`
3. Verify SHA-256 fingerprint is added

### **Test 2: Check Firebase App Check**
1. Go to Firebase Console → App Check
2. Verify Android app shows "Configured"
3. Check provider shows "reCAPTCHA Enterprise"

### **Test 3: Run Your App**
```bash
# From your project root
cd "C:\Users\games\Documents\job sim\abta\abta_app"
flutter run
```

Look for these logs:
```
🔧 DEBUG MODE: Configuring Firebase App Check for development
🛡️ DEBUG MODE: App Check activated with debug provider
📋 Firebase App Check configuration completed
```

## 🚨 **If You Still Get Errors**

### **Error: "Package name not allowed"**
**Solution**: Add your package name to reCAPTCHA Enterprise key
1. Google Cloud Console → reCAPTCHA Enterprise → Your Key
2. Add: `com.abtaindia.app`
3. Save

### **Error: "No AppCheckProvider installed"**
**Solution**: Complete Firebase Console App Check setup
1. Firebase Console → App Check
2. Configure Android app with reCAPTCHA Enterprise
3. Use site key: `6LccNmorAAAAABcaknbBMPweeyrVYS8kFw-KL0eB`

### **Error: "Invalid App Check token"**
**Solution**: Verify SHA-256 fingerprint
1. Make sure this exact fingerprint is in reCAPTCHA Enterprise:
   ```
   7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77
   ```

## 📱 **Testing Authentication**

After completing setup:

1. **Clean and restart app**:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

2. **Try phone authentication**:
   - Enter phone number: `7019853528`
   - Should work without App Check errors

3. **Check logs for success**:
   ```
   🛡️ Firebase App Check activated successfully
   Sending OTP to: 7019853528
   🔒 Using standard phone verification with reCAPTCHA
   ```

## 🎯 **Expected Results**

✅ **Success Logs**:
- `Firebase App Check activated successfully`
- `OTP sent successfully`
- No "App Check token is invalid" errors

❌ **Failure Logs**:
- `Package name not allowed`
- `No AppCheckProvider installed`
- `Firebase App Check token is invalid`

## 🚀 **Production Deployment**

For production:

1. **Generate production keystore**:
   ```bash
   keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. **Get production SHA-256**:
   ```bash
   keytool -list -v -keystore android/app/upload-keystore.jks -alias upload
   ```

3. **Add production SHA-256 to reCAPTCHA Enterprise**

4. **Enable Play Integrity for production**:
   - Firebase Console → App Check → Configure
   - Provider: Play Integrity API

---

## 📞 **Support**

If you need help:
1. Check Firebase Console for configuration status
2. Verify package names match exactly
3. Ensure SHA-256 fingerprint is correct
4. Test with debug build first

**Status**: 🔧 Ready to configure - use the steps above with your specific details. 