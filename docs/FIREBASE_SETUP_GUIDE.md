# Firebase Setup Guide for ABTA App

## ✅ **Your Firebase Project Configuration**

**Project ID:** `abta-4ccf9`  
**Storage Bucket:** `gs://abta-4ccf9.firebasestorage.app`  
**Status:** ✅ Properly configured in your app

---

## 🔧 **Required Firebase Console Setup**

### **1. Enable Required Services**

Go to [Firebase Console](https://console.firebase.google.com/) → Select `abta-4ccf9` project:

#### **Authentication**
- Go to **Authentication** → **Sign-in method**
- Enable **Phone** authentication
- Add your app's SHA-1 fingerprint (for Android)
- Configure reCAPTCHA for web (if needed)

#### **Firestore Database**
- Go to **Firestore Database** → **Create database**
- Choose **Start in test mode** (we'll add security rules)
- Select your preferred region (e.g., `asia-south1` for India)

#### **Storage**
- Go to **Storage** → **Get started**
- Choose **Start in test mode** (we'll add security rules)
- Select the same region as Firestore

---

## 🔒 **Security Rules Setup**

### **1. Firestore Security Rules**
1. Go to **Firestore Database** → **Rules**
2. Copy the rules from `firestore_rules.txt`
3. Replace existing rules and click **Publish**

### **2. Storage Security Rules**
1. Go to **Storage** → **Rules**
2. Copy the rules from `firebase_storage_rules.txt`
3. Replace existing rules and click **Publish**

---

## 👨‍💼 **Admin User Setup**

### **Create Admin Users**
1. Go to **Authentication** → **Users**
2. Find the user you want to make admin
3. Click on the user
4. Go to **Custom claims**
5. Add: `{"admin": true}`
6. Save changes

**Admin users can:**
- View all user data
- Update verification status
- Access admin collections
- Manage app configuration

---

## 📱 **App Configuration Verification**

### **Android Configuration** ✅
- File: `android/app/google-services.json`
- Project ID: `abta-4ccf9` ✅
- Storage Bucket: `abta-4ccf9.firebasestorage.app` ✅

### **iOS Configuration** ✅
- File: `ios/Runner/GoogleService-Info.plist`
- Project ID: `abta-4ccf9` ✅
- Storage Bucket: `abta-4ccf9.firebasestorage.app` ✅

---

## 🗂 **Database Structure**

### **Collections Created by App:**

```
/users/{userId}
├── Basic user information
├── Profile photo URL
├── Contact details
├── Address information
├── Professional details
├── Documents URLs
├── Role-specific data
└── Verification status

/drivers/{userId}
├── Driver-specific data
├── License information
├── Vehicle details
└── Operating areas

/fleet_owners/{userId}
├── Fleet owner data
├── Fleet information
├── Business details
└── Operating areas

/brokers/{userId}
├── Broker-specific data
├── Business registration
├── Specialization areas
└── Operating regions

/transporters/{userId}
├── Transporter data
├── Business details
├── Fleet information
└── Operating areas
```

### **Storage Structure:**

```
/pfp/
├── profile_{userId}_{timestamp}.jpg

/documents/
├── driving_license/
│   └── driving_license_{userId}_{timestamp}.jpg
├── pan_card/
│   └── pan_card_{userId}_{timestamp}.jpg
├── vehicle_registration/
│   └── vehicle_registration_{userId}_{timestamp}.jpg
└── insurance/
    └── insurance_{userId}_{timestamp}.jpg

/vehicle_photos/
├── vehicle_{userId}_{timestamp}_0.jpg
├── vehicle_{userId}_{timestamp}_1.jpg
└── ...
```

---

## 🚀 **Testing Your Setup**

### **1. Test Registration Flow**
1. Run your app: `flutter run`
2. Complete phone verification
3. Select roles
4. Fill basic details + upload profile photo
5. Complete role-specific details + upload documents
6. Verify data is stored in Firebase Console

### **2. Verify Firebase Console**
1. Check **Authentication** → Users (new user should appear)
2. Check **Firestore** → Data (user data in collections)
3. Check **Storage** → Files (uploaded images)

### **3. Test Security Rules**
1. Try accessing another user's data (should fail)
2. Test admin access (should work for admin users)
3. Test file upload permissions

---

## 🔧 **Troubleshooting**

### **Common Issues:**

#### **"Permission denied" errors**
- Check if security rules are published
- Verify user is authenticated
- Check if user has proper permissions

#### **Image upload fails**
- Check internet connection
- Verify Firebase Storage is enabled
- Check file size limits (5MB for profiles, 10MB for documents)
- Ensure file is an image format

#### **Authentication issues**
- Verify phone authentication is enabled
- Check SHA-1 fingerprint for Android
- Verify app package name matches Firebase config

#### **Data not saving**
- Check Firestore is enabled
- Verify security rules allow write access
- Check for validation errors in app logs

---

## 📊 **Monitoring & Analytics**

### **Enable Analytics** (Optional)
1. Go to **Analytics** → **Dashboard**
2. Enable Google Analytics
3. Configure events for user registration, photo uploads, etc.

### **Monitor Usage**
- **Authentication** → Usage tab
- **Firestore** → Usage tab  
- **Storage** → Usage tab

---

## 🔄 **Backup & Maintenance**

### **Regular Tasks:**
1. **Monitor storage usage** - Clean up unused files
2. **Review security rules** - Update as needed
3. **Check user verification** - Process pending verifications
4. **Monitor costs** - Set up billing alerts

### **Backup Strategy:**
1. **Firestore exports** - Schedule regular exports
2. **Storage backups** - Consider Cloud Storage Transfer Service
3. **User data exports** - For compliance requirements

---

## ✅ **Setup Checklist**

- [ ] Firebase project created: `abta-4ccf9`
- [ ] Authentication enabled (Phone)
- [ ] Firestore Database created
- [ ] Storage enabled
- [ ] Security rules applied (Firestore)
- [ ] Security rules applied (Storage)
- [ ] Admin users configured
- [ ] App tested with real registration
- [ ] Data verified in Firebase Console
- [ ] Image uploads tested
- [ ] Security rules tested

---

**🎉 Your Firebase integration is complete and ready for production!**

For support or questions, refer to:
- [Firebase Documentation](https://firebase.google.com/docs)
- [Flutter Firebase Documentation](https://firebase.flutter.dev/)
- Your implementation summary: `FIREBASE_INTEGRATION_SUMMARY.md` 