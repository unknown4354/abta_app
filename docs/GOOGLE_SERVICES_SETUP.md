# Google Services JSON Setup Guide

## 📁 **Where to Place google-services.json Files**

### **Android App Configuration**

Your `google-services.json` file should be placed in the **`android/app/`** directory:

```
abta_app/
├── android/
│   ├── app/
│   │   ├── google-services.json  ← **PLACE YOUR FILE HERE**
│   │   ├── build.gradle
│   │   └── src/
│   ├── build.gradle
│   └── settings.gradle
├── ios/
├── lib/
└── pubspec.yaml
```

### **How to Get google-services.json**

1. **Go to Firebase Console**: https://console.firebase.google.com/
2. **Select your project**: `abta-4ccf9`
3. **Click Project Settings** (gear icon)
4. **Go to General tab**
5. **Find your Android app**: `com.abtaindia.app`
6. **Click "google-services.json"** to download

### **iOS Configuration (if needed)**

For iOS, you need `GoogleService-Info.plist` in the **`ios/Runner/`** directory:

```
abta_app/
├── ios/
│   ├── Runner/
│   │   ├── GoogleService-Info.plist  ← **iOS CONFIG FILE**
│   │   ├── Info.plist
│   │   └── AppDelegate.swift
│   └── Runner.xcodeproj/
```

## 🔧 **Setup Steps**

### **Step 1: Download google-services.json**
1. Go to [Firebase Console](https://console.firebase.google.com/project/abta-4ccf9/settings/general/)
2. Scroll down to "Your apps"
3. Find Android app with package `com.abtaindia.app`
4. Click the "google-services.json" button
5. Download the file

### **Step 2: Place the File**
```bash
# Copy downloaded file to:
android/app/google-services.json
```

### **Step 3: Verify Configuration**
The file should contain your project configuration:
```json
{
  "project_info": {
    "project_number": "YOUR_PROJECT_NUMBER",
    "project_id": "abta-4ccf9",
    "storage_bucket": "abta-4ccf9.firebasestorage.app"
  },
  "client": [
    {
      "client_info": {
        "mobilesdk_app_id": "YOUR_APP_ID",
        "android_client_info": {
          "package_name": "com.abtaindia.app"
        }
      }
    }
  ]
}
```

## ✅ **After Adding the File**

1. **Clean and rebuild** your app:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

2. **Verify connection** in logs:
   ```
   ✅ Firebase Core initialized successfully
   ```

## 🚨 **Common Issues**

### **File Not Found Error**
```
google-services.json not found
```
**Solution**: Ensure file is in `android/app/google-services.json` (not in `android/` root)

### **Package Name Mismatch**
```
Package name mismatch
```
**Solution**: Verify package name in google-services.json matches `com.abtaindia.app`

### **Multiple google-services.json Files**
- Keep only ONE file in `android/app/google-services.json`
- Remove any duplicates from other locations

## 🔒 **Security Notes**

- **Never commit** google-services.json to public repositories
- Add to `.gitignore` if project is public
- Use different configurations for debug/release if needed

## 📱 **Project-Specific Configuration**

Your Firebase project details:
- **Project ID**: `abta-4ccf9`
- **Package Name**: `com.abtaindia.app`
- **App Name**: ABTA

Download your specific configuration from:
https://console.firebase.google.com/project/abta-4ccf9/settings/general/ 