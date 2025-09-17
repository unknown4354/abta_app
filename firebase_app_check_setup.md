# 🔥 Firebase App Check Debug Token Setup

## 🚨 **Current Issue: App Check Token Invalid**

You're getting "Firebase App Check token is invalid" because the debug token needs to be added to Firebase Console.

## ✅ **Quick Fix: Add Debug Token**

### **Step 1: Go to Firebase Console**
1. **Open**: https://console.firebase.google.com/project/abta-4ccf9/settings/appcheck
2. **Navigate to**: App Check section

### **Step 2: Add Debug Token**
1. **Find**: "Debug tokens" section
2. **Click**: "Add token"
3. **Enter this token**:
   ```
   46f5e287-f082-43f4-9784-228bb0c2686b
   ```
4. **Click**: "Add Token"

### **Step 3: Configure Android App**
1. **Find your Android app**: `com.abta.transport.india`
2. **Click**: "Configure"
3. **Choose Provider**: `Debug` (for development)
4. **Click**: "Save"

## 🧪 **Test After Setup**

1. **Clean and rebuild**:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

2. **Test authentication**:
   - Use phone number: `+917019853528`
   - Should work without App Check errors

## ✅ **Expected Results**

After adding the debug token:
- ✅ No more "App Check token is invalid" errors
- ✅ Firebase authentication works normally
- ✅ OTP verification successful

## 📞 **Support Information**

- **Firebase Project**: `abta-4ccf9`
- **Package Name**: `com.abta.transport.india`
- **Debug Token**: `46f5e287-f082-43f4-9784-228bb0c2686b`

---

**Status**: Ready for Firebase Console setup
