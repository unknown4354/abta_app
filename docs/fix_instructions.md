# ABTA App - Error Resolution Guide

## Issues Identified

Based on the application logs, there are three major issues that need to be fixed:

### 1. Missing Properties in ViewModel Classes

The app is trying to access properties that don't exist in the view model classes. This is causing compilation errors:

- In `LoginViewModel`:
  - Missing: `emailController`, `passwordController`, `isPasswordVisible`, `onForgotPassword`, `onLogin`, and `togglePasswordVisibility`

- In `RegisterViewModel`:
  - Missing: `emailController`, `passwordController`, `confirmPasswordController`, `isPasswordVisible`, `togglePasswordVisibility`, and `onNext`

### 2. Firebase Firestore API Not Enabled

The app is trying to use Firestore, but the API is not enabled for the Firebase project. This is causing runtime errors:

```
Cloud Firestore API has not been used in project abta-app before or it is disabled. 
Enable it by visiting https://console.developers.google.com/apis/api/firestore.googleapis.com/overview?project=abta-app then retry.
```

### 3. Firestore Security Rules

After enabling the Firestore API, you're encountering permission errors:

```
Stream closed with status: Status{code=PERMISSION_DENIED, description=Missing or insufficient permissions.
```

Specifically, the phone number lookup functionality fails with:

```
Listen for Query(target=Query(users where phone==7019853528 order by __name__);limitType=LIMIT_TO_FIRST) failed: Status{code=PERMISSION_DENIED, description=Missing or insufficient permissions., cause=null}
```

This means the security rules for your Firestore database are too restrictive, particularly for queries that need to check if a phone number exists in the users collection.

## How to Fix

### 1. ViewModel Properties

The code has been updated to include all missing properties:

- `LoginViewModel`: Added email/password fields, visibility toggle, and authentication methods.
- `RegisterViewModel`: Added email/password fields, confirmation field, visibility toggle, and registration method.

### 2. Enable Firestore API

To fix the Firestore API issue, you need to:

1. Go to the [Google Cloud Console](https://console.cloud.google.com)
2. Navigate to your project "abta-app"
3. Go to APIs & Services > Library
4. Search for "Cloud Firestore API"
5. Click "Enable"

Alternatively, you can directly visit:
https://console.developers.google.com/apis/api/firestore.googleapis.com/overview?project=abta-app

**Important Notes:**
- After enabling the API, it may take a few minutes for the changes to propagate.

### 3. Update Firestore Security Rules

To fix the permission issues, you need to update your Firestore security rules:

1. Go to the [Firebase Console](https://console.firebase.google.com/)
2. Navigate to your project "abta-app"
3. Go to Firestore Database > Rules
4. Update the rules to allow phone number lookups.

#### For Development (Recommended for now)

For development purposes, you should use the simplified rules that allow phone lookups:

```
// DEVELOPMENT USE ONLY - SIMPLIFIED RULES
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow authenticated users to read all user documents (needed for phone lookups)
    match /users/{document=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    
    // Allow authenticated users to read and write driver/fleet owner details
    match /driverDetails/{document=**} {
      allow read, write: if request.auth != null;
    }
    
    match /fleetOwnerDetails/{document=**} {
      allow read, write: if request.auth != null;
    }
    
    // Default rule - deny access to other collections
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

These rules allow any authenticated user to query the users collection, which is necessary for the phone number lookup feature to work.

#### For Production (Later)

For a production environment, you'll want more restrictive rules that still allow for phone lookups:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow querying users collection for phone lookup
    match /users {
      // Allow authenticated users to query/list users (needed for phone lookups)
      allow list: if request.auth != null;
      
      // For individual user documents, allow read/write only to the owner
      match /{userId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
    
    // Allow authenticated users to read and write their own driver details
    match /driverDetails/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Allow authenticated users to read and write their own fleet owner details
    match /fleetOwnerDetails/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Default rule - deny all other access
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

This is more secure but might need further refinement based on your app's specific needs.

## Other Performance Issues

The logs also show performance issues that should be addressed:

```
I/Choreographer( 6385): Skipped 1454 frames! The application may be doing too much work on its main thread.
```

This indicates that the app is performing heavy operations on the main thread, causing the UI to stutter. To fix this:

1. Move intensive operations to background threads/isolates
2. Optimize Firebase operations
3. Consider using pagination for data loading
4. Reduce widget rebuilds by using const for static widgets

## Going Forward

After implementing these fixes:

1. Test the authentication flow completely
2. Verify Firestore operations work as expected, particularly the phone number lookup functionality
3. Monitor performance to ensure the app remains responsive 