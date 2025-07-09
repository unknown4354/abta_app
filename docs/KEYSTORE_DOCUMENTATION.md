# ABTA Android App - Keystore Documentation

## 📋 Keystore Details

### File Information
- **File Location**: `android/app/upload-keystore.jks`
- **File Size**: 2,760 bytes
- **Creation Date**: June 30, 2025
- **Backup Location**: `android/app/upload-keystore-backup.jks`

### Authentication Details
- **Store Password**: `ABTAIndia@123`
- **Key Password**: `ABTAIndia@123`
- **Key Alias**: `upload`

### Algorithm & Security
- **Algorithm**: RSA with 2048-bit key size
- **Signature Algorithm**: SHA384withRSA
- **Validity Period**: 10,000 days (~27 years)
- **Certificate Type**: Self-signed certificate

### Certificate Details
- **Common Name (CN)**: ABTA India
- **Organizational Unit (OU)**: Transport
- **Organization (O)**: ABTA India
- **Locality (L)**: Mumbai
- **State/Province (ST)**: Maharashtra
- **Country (C)**: IN

## 🔒 Security Features

- **2048-bit RSA encryption** (industry standard)
- **SHA384withRSA signature algorithm** (secure hash)
- **Self-signed certificate** valid for 27+ years
- **Strong password protection** with special characters

## 📁 Configuration Files

### key.properties
Located at project root: `key.properties`
```properties
storePassword=ABTAIndia@123
keyPassword=ABTAIndia@123
keyAlias=upload
storeFile=android/app/upload-keystore.jks
```

### Android Gradle Configuration
The keystore is configured in `android/app/build.gradle` with the following signing configuration:

```gradle
android {
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile file(keystoreProperties['storeFile'])
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

## 🛠️ Usage Instructions

### Building Signed APK
```bash
cd android
./gradlew assembleRelease
```

### Building App Bundle (AAB)
```bash
cd android
./gradlew bundleRelease
```

### Verifying Keystore
```bash
keytool -list -v -keystore android/app/upload-keystore.jks -storepass ABTAIndia@123
```

## 🔐 Security Best Practices

1. **Never commit the keystore file to version control**
2. **Keep backups of the keystore in secure locations**
3. **Store passwords in environment variables for CI/CD**
4. **Regularly verify keystore integrity**
5. **Maintain secure access to keystore files**

## 📝 Important Notes

- **Keystore Loss Warning**: If this keystore is lost, you cannot update the app on Google Play Store
- **Password Security**: The keystore password should be stored securely and not shared publicly
- **Backup Strategy**: Always maintain secure backups of the keystore file
- **Validity**: The certificate is valid until approximately 2052

## 🔄 Backup Information

- **Original Keystore Backup**: `android/app/upload-keystore-backup.jks` (2,552 bytes)
- **Backup Date**: June 30, 2025
- **Backup Status**: Previous keystore safely backed up before new keystore creation

## 📞 Emergency Procedures

### If Keystore is Lost:
1. Check backup locations immediately
2. Contact Google Play Console support
3. May require creating new app listing if keystore cannot be recovered

### If Password is Forgotten:
1. Check `key.properties` file
2. Check secure password storage
3. Keystore cannot be recovered without password

---

**Created**: June 30, 2025  
**Last Updated**: June 30, 2025  
**Version**: 1.0  
**Status**: Active 