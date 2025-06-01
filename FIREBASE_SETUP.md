# Firebase Setup Guide

This guide will help you set up Firebase Authentication for the ABTA App.

## Prerequisites

1. A Google account
2. Flutter SDK installed

## Steps to Set Up Firebase

### 1. Create a Firebase Project

1. Go to the [Firebase Console](https://console.firebase.google.com/)
2. Click **Add project**
3. Enter "ABTA App" as the project name
4. Follow the setup wizard (you can disable Google Analytics if you don't need it)
5. Click **Create project**

### 2. Register Your App with Firebase

#### Android

1. In the Firebase console, click the **Android** icon to add an Android app
2. Enter the package name: `com.example.abta_app` (or your custom package name)
3. Enter a nickname (optional)
4. Click **Register app**
5. Download the `google-services.json` file
6. Replace the placeholder file in `android/app/google-services.json` with the downloaded file

#### iOS (Optional)

1. In the Firebase console, click the **iOS** icon to add an iOS app
2. Enter the Bundle ID from your Xcode project
3. Enter a nickname (optional)
4. Click **Register app**
5. Download the `GoogleService-Info.plist` file
6. Add the file to your Xcode project (open the iOS folder in Xcode and add the file to the Runner target)

### 3. Enable Authentication Methods

1. In the Firebase console, go to **Build** > **Authentication**
2. Click **Get started**
3. Enable the following sign-in methods:
   - **Phone** (make sure to add test phone numbers if using Firebase Phone Auth in development)
   - **Google**
4. Save your changes

### 4. Configure SHA-1 for Android (for Google Sign-In)

1. Get your debug SHA-1 by running this command in your project directory:
   ```
   cd android && ./gradlew signingReport
   ```
2. Copy the SHA-1 value from the debug configuration
3. In the Firebase console, go to **Project settings** > **Your apps** > **Android app**
4. Click **Add fingerprint** and paste your SHA-1 value

### 5. Update the App Configuration

The necessary code changes have already been made to the app. After completing the steps above, you should be able to run the app with Firebase Authentication.

## Testing Authentication

1. Run the app
2. Try logging in with:
   - Phone number (you'll need to use a test phone number if in development)
   - Google Sign-In

## Troubleshooting

### Common Issues

1. **Build fails**: Make sure you've added the `google-services.json` file to the correct location
2. **Authentication fails**: Check that you've enabled the auth methods in the Firebase console
3. **Google Sign-In doesn't work**: Verify that you've added the correct SHA-1 fingerprint

### Error Messages

- "FirebaseException: API key not valid": The `google-services.json` file is missing or invalid
- "Sign in failed: com.google.firebase.FirebaseException: An internal error has occurred": Check your Firebase project configuration

## Additional Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev/docs/overview/) 