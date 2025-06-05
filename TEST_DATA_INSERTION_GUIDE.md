# Test Data Insertion Guide

This guide explains how to insert test users (fleet owners, brokers, and transporters) into your ABTA app database.

## Methods Available

### 1. 🎮 In-App UI Method (Recommended for Development)

The easiest way to insert test users is through the app's UI:

1. **Open the App** and navigate to the **Directory/Search** screen
2. **Look for the floating action buttons** on the bottom right:
   - **Green button** (📦): Insert Test Users
   - **Orange button** (🐛): Test Firebase Connection
3. **Tap the green "Insert Test Users" button**
4. **Choose from the options:**
   - **Quick Setup**: Creates 15 users of each type (45 total) - fastest option
   - **Fleet Owners Only**: Creates 10 fleet owner test users
   - **Brokers Only**: Creates 10 broker test users  
   - **Transporters Only**: Creates 10 transporter test users
   - **Custom Amount**: Set custom numbers for each user type

### 2. 🛠️ Programmatic Method (For Developers)

Use the `TestDataManager` service directly in your code:

```dart
// Get the service
final testDataManager = Get.find<TestDataManager>();

// Quick insertion (15 of each type)
await testDataManager.insertDefaultTestUsers();

// Custom amounts
await testDataManager.insertCustomTestUsers(
  fleetOwners: 20,
  brokers: 15,
  transporters: 25,
);

// Single user type
await testDataManager.insertTestUsersForType(UserType.fleetOwner, 10);

// Get statistics after insertion
final stats = await testDataManager.getUserStats();
print('Total users: ${stats['total']}');
```

### 3. 📜 Command Line Script Method

Run the standalone script from your terminal:

```bash
# Quick setup (15 of each type)
dart scripts/populate_test_data.dart quick

# Specific user types
dart scripts/populate_test_data.dart fleet 20
dart scripts/populate_test_data.dart brokers 15
dart scripts/populate_test_data.dart transporters 25

# Custom amounts
dart scripts/populate_test_data.dart custom 20 15 25

# Interactive mode (no arguments)
dart scripts/populate_test_data.dart
```

## What Gets Created

### Fleet Owner Test Users
- **Company Names**: Like "Express Logistics Pvt Ltd", "Swift Transport Pvt Ltd"
- **Fleet Sizes**: Random between 5-55 vehicles
- **Locations**: Major Indian cities (Mumbai, Delhi, Bangalore, etc.)
- **Business Registration Numbers**: Realistic GST format
- **Email**: Auto-generated based on company name
- **Phone**: Random Indian mobile numbers (+91)
- **Ratings**: Between 3.0-5.0 stars
- **Verification Status**: Randomly assigned

### Broker Test Users
- **Company Names**: Like "Express Brokers", "Swift Brokers"
- **License Numbers**: Format "BR" + 6 digits
- **Operating Areas**: Multiple Indian cities
- **Years of Experience**: 1-20 years
- **Email**: Auto-generated (e.g., expressbrokers@example.com)
- **Phone**: Random Indian mobile numbers
- **Ratings**: Between 3.0-5.0 stars
- **Verification Status**: Randomly assigned

### Transporter Test Users
- **Company Names**: Like "Express Cargo Transport", "Swift Solutions Transport"
- **License Numbers**: Format "TR" + 6 digits
- **Service Areas**: Indian cities and regions
- **Years of Experience**: 1-18 years
- **Email**: Auto-generated (e.g., expresstransport@example.com)
- **Phone**: Random Indian mobile numbers
- **Ratings**: Between 3.0-5.0 stars
- **Verification Status**: Randomly assigned

## Database Structure

Each test user is stored in Firestore with the following structure:

```json
{
  "id": "auto-generated-id",
  "name": "Company/User Name",
  "email": "user@example.com",
  "phoneNumber": "+91 9876543210",
  "userType": "UserType.fleetOwner",
  "isActive": true,
  "phoneVerified": true/false,
  "emailVerified": true/false,
  "createdAt": "2024-01-01T00:00:00.000Z",
  "lastLogin": "2024-01-01T00:00:00.000Z",
  "location": "Mumbai, Maharashtra",
  "rating": 4.2,
  "specificFields": {
    // User type specific fields
    "Company Name": "Express Logistics Pvt Ltd",
    "Fleet Size": "25",
    "Business Registration Number": "27AAAAA1234A1Z56"
  }
}
```

## Safety Features

- ✅ **Batch Operations**: Uses Firestore batch writes for efficiency
- ✅ **Error Handling**: Comprehensive error catching and user feedback
- ✅ **Progress Indicators**: Loading dialogs during insertion
- ✅ **Verification**: Test Firebase connection before insertion
- ✅ **Cache Management**: Automatically clears cache after insertion
- ✅ **Realistic Data**: Uses Indian names, cities, and phone numbers

## Troubleshooting

### If Test Data Insertion Fails:

1. **Check Firebase Connection**:
   - Tap the orange "Test Firebase" button first
   - Ensure you have internet connection
   - Verify Firebase configuration

2. **Check Permissions**:
   - Ensure your Firebase Firestore rules allow writes
   - Check if you're authenticated properly

3. **Check Console Logs**:
   - Look for detailed error messages in the Flutter console
   - Check for any network or authentication errors

### Common Issues:

- **"Service not found"**: Restart the app to ensure services are properly initialized
- **"Permission denied"**: Check Firestore security rules
- **"Network error"**: Verify internet connection and Firebase configuration

## Verification

After insertion, you can verify the data by:

1. **Using the Search/Directory feature** in the app
2. **Checking Firestore Console** in Firebase
3. **Running the user statistics method**:
   ```dart
   final stats = await testDataManager.getUserStats();
   ```

## Cleanup (Optional)

To clear the cache (not delete users):
```dart
final userDatabaseService = Get.find<UserDatabaseService>();
userDatabaseService.clearCache();
```

**Note**: The current implementation doesn't include a delete function for safety. To actually delete test users, you would need to do it manually through Firebase Console or implement a custom deletion method.

---

## Quick Start Summary

**For the fastest setup:**

1. Open your ABTA app
2. Go to Directory/Search screen  
3. Tap the green floating action button (📦)
4. Select "Quick Setup"
5. Wait for the success message
6. Browse users by switching between Fleet/Brokers/Transport tabs

That's it! You now have 45 test users (15 of each type) in your database. 🎉 