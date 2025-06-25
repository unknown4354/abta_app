# Debug Certificate Commands for Firebase App Check Setup

## 🔑 **Get SHA-256 Fingerprint for Firebase Configuration**

### **Windows (Your Current System)**
```powershell
# Navigate to your Java installation directory
cd "C:\Program Files\Java\jdk-*\bin"

# Run keytool command
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

### **Alternative Method (if above doesn't work)**
```powershell
# Use Android SDK keytool
cd "C:\Users\%USERNAME%\AppData\Local\Android\Sdk\build-tools\*"
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

### **Using Android Studio Terminal**
1. Open Android Studio
2. Open Terminal (View → Tool Windows → Terminal)
3. Run:
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

## 📋 **What to Look For**

Look for this section in the output:
```
Certificate fingerprints:
         SHA1: XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX
         SHA256: XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX
```

**Copy the SHA-256 value** (the longer one) - you'll need this for Firebase App Check configuration.

## 🔧 **Quick Test Commands**

### **Test if debug keystore exists**
```powershell
dir "%USERPROFILE%\.android\debug.keystore"
```

### **Check Flutter installation**
```powershell
flutter doctor
```

### **Check current app signing**
```powershell
cd android
gradlew signingReport
```

## 🚀 **Next Steps After Getting SHA-256**

1. **Copy the SHA-256 fingerprint**
2. **Go to Google Cloud Console** → reCAPTCHA Enterprise
3. **Add the fingerprint to your Android app configuration**
4. **Update the site key in AndroidManifest.xml**
5. **Test authentication again**

## 💡 **Troubleshooting**

### **If keytool command not found:**
1. Find Java installation: `where java`
2. Navigate to bin folder in that directory
3. Run keytool from there

### **If debug.keystore not found:**
1. Run any Android app in debug mode first
2. Android Studio will create the debug keystore automatically
3. Try the command again

---

**Run these commands now to get your SHA-256 fingerprint for Firebase App Check setup!** 