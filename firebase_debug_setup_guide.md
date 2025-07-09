# Firebase Debug Setup Guide

## Current Issue: Authentication Blocked

Your Firebase authentication is currently blocked due to:
1. API key restrictions
2. Missing debug certificates  
3. App Check attestation failures
4. Rate limiting from multiple failed attempts

## Step-by-Step Fix

### 1. 🔑 Fix API Key Restrictions

1. Go to [Google Cloud Console](https://console.cloud.google.com/apis/credentials?project=abta-4ccf9)
2. Find API key: `AIzaSyDmTEIrBSK_EvjB728LjfPKCEKWNcfrbfI`
3. Click "Edit" on the API key
4. Under "Application restrictions":
   - Temporarily select "None" for development
   - OR add your debug SHA-1/SHA-256 certificates
5. Save changes

### 2. 📱 Add Debug Certificates to Firebase

1. Get debug certificates (run in terminal):
   ```bash
   # Windows
   keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
   
   # Mac/Linux  
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
   ```

2. Copy SHA-1 and SHA-256 fingerprints

3. Add to Firebase:
   - Go to [Firebase Console](https://console.firebase.google.com/project/abta-4ccf9/settings/general)
   - Click your Android app
   - Click "Add fingerprint"
   - Add both SHA-1 and SHA-256

### 3. 🛡️ Configure App Check

1. Go to [Firebase App Check](https://console.firebase.google.com/project/abta-4ccf9/appcheck)
2. Click "Apps" tab
3. Find your Android app
4. Add debug token: `fa06e964-dc2f-41d9-a62f-6f5f86fbebb5`

### 4. 📞 Add Test Phone Numbers

1. Go to [Firebase Authentication](https://console.firebase.google.com/project/abta-4ccf9/authentication/settings)
2. Scroll to "Phone numbers for testing"
3. Add: `+917892520414` with verification code `123456`

### 5. ⏱️ Wait for Rate Limits to Reset

Current status: Device temporarily blocked due to unusual activity
- Wait 1-2 hours before testing
- Or use different test phone numbers

### 6. 🔄 Clean and Test

```bash
flutter clean
flutter pub get
flutter run
```

## Verification

After completing all steps, you should see:
```
✅ Firebase Auth configured for REAL OTP in debug mode
🔒 REAL OTP MODE: Sending actual SMS OTP
📱 You will receive a real SMS with OTP code
```

## Troubleshooting

If issues persist:
1. Check Firebase Console for any red error indicators
2. Verify package name matches: `com.abtaindia.app`
3. Ensure certificates were added correctly
4. Wait longer for rate limits to reset

Last updated: 2025-07-09 23:38:11.616392
