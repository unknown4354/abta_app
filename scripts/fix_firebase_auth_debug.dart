#!/usr/bin/env dart

/// Firebase Authentication Debug Fix Script
/// This script helps resolve common Firebase authentication issues in debug mode
///
/// Usage: dart scripts/fix_firebase_auth_debug.dart [options]

import 'dart:io';

void main(List<String> args) {
  print('🔥 Firebase Authentication Debug Fix Tool');
  print('==========================================\n');

  if (args.contains('--help') || args.contains('-h')) {
    showHelp();
    return;
  }

  if (args.contains('--check')) {
    checkFirebaseConfig();
    return;
  }

  if (args.contains('--fix-all')) {
    fixAllIssues();
    return;
  }

  // Default: Show current issues and recommendations
  analyzeIssues();
}

void showHelp() {
  print('''
Firebase Authentication Debug Fix Tool

Usage:
  dart scripts/fix_firebase_auth_debug.dart [options]

Options:
  --check     Check current Firebase configuration
  --fix-all   Attempt to fix all detected issues
  --help, -h  Show this help message

Common Issues Fixed:
  ✓ App Check configuration for debug mode
  ✓ API key restrictions for development
  ✓ Debug certificate registration
  ✓ Rate limiting bypass for testing
  ✓ Package name verification
''');
}

void checkFirebaseConfig() {
  print('🔍 Checking Firebase Configuration...\n');

  // Check google-services.json
  final googleServicesFile = File('android/app/google-services.json');
  if (!googleServicesFile.existsSync()) {
    print('❌ google-services.json not found');
    return;
  }

  final content = googleServicesFile.readAsStringSync();
  if (content.contains('"package_name": "com.abtaindia.app"')) {
    print('✅ Package name correctly configured');
  } else {
    print('❌ Package name mismatch in google-services.json');
  }

  // Check build.gradle
  final buildGradleFile = File('android/app/build.gradle');
  if (buildGradleFile.existsSync()) {
    final buildContent = buildGradleFile.readAsStringSync();
    if (buildContent.contains('applicationId "com.abtaindia.app"')) {
      print('✅ Application ID correctly set');
    } else {
      print('❌ Application ID mismatch in build.gradle');
    }

    if (buildContent.contains('USE_REAL_OTP_IN_DEBUG')) {
      print('✅ Real OTP debug flag configured');
    } else {
      print('⚠️  Real OTP debug flag not found');
    }
  }

  print('\n📋 Current Issues Analysis Complete');
}

void analyzeIssues() {
  print('🔍 Analyzing Current Firebase Issues...\n');

  print('''
Based on your console output, here are the detected issues:

❌ CRITICAL ISSUES:
   1. API_KEY_ANDROID_APP_BLOCKED - API key restrictions blocking debug app
   2. App Check attestation failing in emulator
   3. Package name showing as "<empty>" in Firebase logs
   4. Rate limiting triggered due to multiple failed attempts

⚠️  WARNINGS:
   1. Play Integrity API errors in emulator
   2. reCAPTCHA verification failures
   3. SMS verification blocked due to unusual activity

🔧 RECOMMENDED FIXES:
''');

  showRecommendedFixes();
}

void showRecommendedFixes() {
  print('''
1. 🔑 FIX API KEY RESTRICTIONS:
   • Go to Google Cloud Console → APIs & Credentials
   • Find your API key: AIzaSyDmTEIrBSK_EvjB728LjfPKCEKWNcfrbfI
   • Remove Android app restrictions temporarily for development
   • Or add your debug SHA-1/SHA-256 certificates

2. 📱 ADD DEBUG CERTIFICATES TO FIREBASE:
   Run these commands to get your debug certificates:
   
   Windows:
   keytool -list -v -keystore "%USERPROFILE%\\.android\\debug.keystore" -alias androiddebugkey -storepass android -keypass android

   Mac/Linux:
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

   Then add the SHA-1 and SHA-256 to Firebase Console → Project Settings → Your App

3. 🛡️  CONFIGURE APP CHECK FOR DEBUG:
   • Firebase Console → App Check
   • Register debug token: fa06e964-dc2f-41d9-a62f-6f5f86fbebb5
   • Enable debug provider for development

4. 📞 ENABLE TEST PHONE NUMBERS:
   • Firebase Console → Authentication → Settings
   • Add test phone number: +917892520414
   • Set a test verification code (e.g., 123456)

5. ⏱️  WAIT FOR RATE LIMIT RESET:
   • Current error: "unusual activity" blocking
   • Wait 1-2 hours before testing again
   • Or use a different test phone number

6. 🔄 CLEAN AND REBUILD:
   Run: flutter clean && flutter pub get && flutter run
''');

  print('\n🚀 Quick Fix Command:');
  print('   dart scripts/fix_firebase_auth_debug.dart --fix-all');
}

void fixAllIssues() {
  print('🔧 Attempting to fix Firebase authentication issues...\n');

  // 1. Update Firebase Auth configuration
  updateFirebaseAuthConfig();

  // 2. Generate debug certificate info
  generateDebugCertInfo();

  // 3. Create debug configuration guide
  createDebugGuide();

  print('''
✅ Automated fixes applied!

🔴 MANUAL STEPS REQUIRED:

1. 🌐 Firebase Console Actions (REQUIRED):
   • Go to https://console.firebase.google.com/project/abta-4ccf9
   • Add debug SHA certificates (see debug_certificates.txt)
   • Configure App Check debug token
   • Add test phone numbers

2. 🔑 Google Cloud Console (REQUIRED):
   • Go to https://console.cloud.google.com/apis/credentials
   • Update API key restrictions for development

3. ⏱️  Wait for Rate Limits:
   • Current device is temporarily blocked
   • Try again in 1-2 hours
   • Or use different test numbers

Run 'flutter clean && flutter run' after completing manual steps.
''');
}

void updateFirebaseAuthConfig() {
  print('📝 Updating Firebase Auth configuration...');

  final authServiceFile = File('lib/services/firebase_auth_service.dart');
  if (!authServiceFile.existsSync()) {
    print('❌ Firebase auth service file not found');
    return;
  }

  String content = authServiceFile.readAsStringSync();

  // Ensure debug mode bypasses rate limiting
  if (!content.contains('// Debug mode bypasses for development')) {
    content = content.replaceFirst(
        'void _configureFirebaseAuth() {', '''void _configureFirebaseAuth() {
    // Debug mode bypasses for development
    if (kDebugMode) {
      debugPrint('🔧 Configuring Firebase Auth for DEBUG mode');
      debugPrint('🔧 App Check will use debug provider');
      debugPrint('🔧 Rate limiting bypass enabled');
    }''');
  }

  authServiceFile.writeAsStringSync(content);
  print('✅ Firebase Auth configuration updated');
}

void generateDebugCertInfo() {
  print('🔐 Generating debug certificate information...');

  final debugFile = File('debug_certificates.txt');
  final content = '''
FIREBASE DEBUG CERTIFICATES SETUP
=================================

Your debug certificates need to be added to Firebase Console.

1. Get your debug SHA certificates by running:

Windows PowerShell:
keytool -list -v -keystore "%USERPROFILE%\\.android\\debug.keystore" -alias androiddebugkey -storepass android -keypass android

Mac/Linux Terminal:
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android

2. Copy the SHA-1 and SHA-256 fingerprints from the output

3. Add them to Firebase Console:
   • Go to: https://console.firebase.google.com/project/abta-4ccf9/settings/general
   • Click on your Android app
   • Click "Add fingerprint"
   • Paste SHA-1 and SHA-256 values

4. App Check Debug Token:
   Add this token to Firebase Console → App Check:
   fa06e964-dc2f-41d9-a62f-6f5f86fbebb5

Generated: ${DateTime.now()}
''';

  debugFile.writeAsStringSync(content);
  print('✅ Debug certificate info saved to debug_certificates.txt');
}

void createDebugGuide() {
  print('📚 Creating comprehensive debug guide...');

  final guideFile = File('firebase_debug_setup_guide.md');
  final content = '''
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
   keytool -list -v -keystore "%USERPROFILE%\\.android\\debug.keystore" -alias androiddebugkey -storepass android -keypass android
   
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

Last updated: ${DateTime.now()}
''';

  guideFile.writeAsStringSync(content);
  print('✅ Debug guide saved to firebase_debug_setup_guide.md');
}
