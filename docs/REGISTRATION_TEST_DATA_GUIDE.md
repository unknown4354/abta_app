# ABTA Registration Test Data Guide

## Overview

This guide covers the comprehensive test data system for ABTA app user registration. The system generates realistic test data for all user types and uploads it to Firestore for development and testing purposes.

## 📋 System Components

### 1. Test Data Generator (`scripts/create_registration_test_data.dart`)
- Generates 140 realistic user registrations
- Supports all user types: Drivers, Fleet Owners, Brokers, Transporters, Multi-Role users
- Creates comprehensive data based on actual registration form fields
- Outputs structured JSON files

### 2. Firestore Uploader (`scripts/upload_registration_data_to_firestore.dart`)
- Uploads generated test data to Firestore
- Creates proper collections and indices
- Handles data type conversions
- Provides analytics and metadata

### 3. Master Setup Script (`scripts/setup_registration_test_data.dart`)
- Combines both operations in a single command
- Handles error management
- Provides complete progress reporting

## 🚀 Quick Start

### Option 1: Complete Setup (Recommended)
```bash
dart run scripts/setup_registration_test_data.dart
```

### Option 2: Step-by-Step
```bash
# Generate test data files
dart run scripts/create_registration_test_data.dart

# Upload to Firestore
dart run scripts/upload_registration_data_to_firestore.dart
```

## 📊 Generated Data Structure

### User Types and Counts
- **Drivers**: 50 users
- **Fleet Owners**: 30 users
- **Brokers**: 25 users
- **Transporters**: 20 users
- **Multi-Role Users**: 15 users
- **Total**: 140 users

### Common Fields (All Users)
Based on `SmartRegistrationFormFields.commonFields`:

```dart
{
  "fullName": "Rajesh Kumar",
  "phoneNumber": "+91 9876543210",
  "alternateNumber": "+91 9123456789", // Optional
  "email": "rajesh.kumar@gmail.com",
  "profilePhoto": "profile_driver_1.jpg", // Optional
  "languagesSpoken": ["Hindi", "English", "Marathi"],
  "yearsInTransport": 5,
  "hearAboutUs": "Google Search",
  "reference1Name": "Suresh Patel",
  "reference1Contact": "+91 9234567890",
  "reference2Name": "Amit Singh",
  "reference2Contact": "+91 9345678901",
  
  // Registration metadata
  "registrationStep": "completed",
  "registrationCompletedAt": "2024-01-15T10:30:00Z",
  "documentsSubmitted": true,
  "verificationStatus": "verified|pending|in_review",
  "isActive": true,
  "phoneVerified": true,
  "emailVerified": true,
  "createdAt": "2024-01-10T09:00:00Z",
  "lastLogin": "2024-01-15T14:30:00Z",
  "rating": 4.2,
  "totalTrips": 45,
  "location": "Mumbai, Maharashtra"
}
```

### Driver-Specific Fields
Based on `SmartRegistrationFormFields.driverFields`:

```dart
{
  "userRoles": ["UserType.driver"],
  "selectedRoles": ["driver"],
  "homeAddress": "15, Main Road, Sector 12, Mumbai, Maharashtra - 400001",
  "aadhaarNumber": "123456789012",
  "panNumber": "ABCDE1234F", // Optional
  "drivingLicenseNumber": "MH0120241234567",
  "drivingLicensePhoto": "license_photo_1.jpg",
  "truckTypePreference": ["Heavy Truck", "Container"],
  "drivingExperience": 8,
  "policeVerification": "Yes"
}
```

### Fleet Owner-Specific Fields
Based on `SmartRegistrationFormFields.fleetOwnerFields`:

```dart
{
  "userRoles": ["UserType.fleetOwner"],
  "selectedRoles": ["fleetOwner"],
  "numberOfTrucks": 25,
  "vehicleTypesOwned": ["Heavy Truck", "Medium Truck", "Trailer"],
  "gstNumber": "27ABCDE1234F1Z5", // Optional
  "panNumber": "ABCDE1234F",
  "businessAddress": "20, Business Street, Industrial Area, Mumbai, Maharashtra - 400001",
  "branchOffices": ["Mumbai", "Pune", "Delhi"],
  "companyName": "Express Logistics",
  "businessRegistrationNumber": "BRN2020123456",
  "fleetCapacity": 500
}
```

### Broker-Specific Fields
Based on `SmartRegistrationFormFields.brokerFields`:

```dart
{
  "userRoles": ["UserType.broker"],
  "selectedRoles": ["broker"],
  "gstNumber": "27ABCDE1234F1Z5",
  "businessAddress": "10, Trade Center, Commercial District, Mumbai, Maharashtra - 400001",
  "branchOffices": ["Mumbai", "Delhi", "Bangalore"],
  "panNumber": "ABCDE1234F",
  "operatingRoutes": [
    {
      "from": "Mumbai",
      "to": "Delhi",
      "distance": "1400 km",
      "avgTime": "18 hours"
    }
  ],
  "vehicleTypesHandled": ["Heavy Truck", "Container", "Trailer"],
  "brokerLicenseNumber": "BRMH123456",
  "operatingAreas": ["Maharashtra", "Gujarat", "Rajasthan"],
  "specialization": ["Heavy Machinery", "Electronics"]
}
```

### Transporter-Specific Fields
Based on `SmartRegistrationFormFields.transporterFields`:

```dart
{
  "userRoles": ["UserType.transporter"],
  "selectedRoles": ["transporter"],
  "gstNumber": "27ABCDE1234F1Z5",
  "businessAddress": "5, Transport Hub, Logistics Zone, Mumbai, Maharashtra - 400001",
  "branchOffices": ["Mumbai", "Chennai", "Kolkata"],
  "panNumber": "ABCDE1234F",
  "operatingRoutes": [
    {
      "from": "Mumbai",
      "to": "Chennai",
      "distance": "1300 km",
      "avgTime": "20 hours"
    }
  ],
  "ownsTrucks": "Yes",
  "operatingStates": ["Maharashtra", "Tamil Nadu", "Karnataka"],
  "cargoTypes": ["FMCG", "Electronics", "General Cargo"],
  "maxLoadCapacity": 35,
  "companyName": "Swift Transport",
  "transportLicenseNumber": "TLMH123456",
  "serviceAreas": "Maharashtra, Gujarat, Karnataka",
  "serviceTypes": ["Door-to-Door", "Express Delivery"]
}
```

### Multi-Role Users
Users with multiple roles (e.g., Fleet Owner + Broker):

```dart
{
  "userRoles": ["UserType.fleetOwner", "UserType.broker"],
  "selectedRoles": ["fleetOwner", "broker"],
  // Combined fields from both roles
  // Unified fields where applicable (e.g., single GST number, business address)
}
```

## 🗃️ Firestore Collections

### Main Collections
1. **`users`** - Primary collection with all user data
2. **`drivers`** - Driver-specific collection
3. **`fleet_owners`** - Fleet owner-specific collection
4. **`brokers`** - Broker-specific collection
5. **`transporters`** - Transporter-specific collection
6. **`multi_role_users`** - Multi-role user collection

### Metadata Collections
1. **`analytics`** - Upload statistics and metadata
2. **`search_indices`** - Search index configurations
3. **`sample_queries`** - Example query templates

## 🔍 Sample Queries

### Get All Drivers
```dart
FirebaseFirestore.instance
    .collection('users')
    .where('selectedRoles', arrayContains: 'driver')
    .get();
```

### Get Verified Fleet Owners
```dart
FirebaseFirestore.instance
    .collection('users')
    .where('selectedRoles', arrayContains: 'fleetOwner')
    .where('verificationStatus', isEqualTo: 'verified')
    .get();
```

### Get Users by Location
```dart
FirebaseFirestore.instance
    .collection('users')
    .where('location', isGreaterThanOrEqualTo: 'Mumbai')
    .where('location', isLessThan: 'Mumbaj')
    .get();
```

### Get Multi-Role Users
```dart
FirebaseFirestore.instance
    .collection('users')
    .where('selectedRoles', arrayContainsAny: ['fleetOwner', 'broker', 'transporter'])
    .get();
```

## 📁 Output Files

The data generator creates:

```
registration_test_data/
├── drivers_registration_data.json          (50 drivers)
├── fleet_owners_registration_data.json     (30 fleet owners)
├── brokers_registration_data.json          (25 brokers)
├── transporters_registration_data.json     (20 transporters)
├── multi_role_registration_data.json       (15 multi-role users)
└── registration_data_summary.json          (Summary and metadata)
```

## 🔧 Customization

### Modify User Counts
Edit the counts in `RegistrationTestDataGenerator.generateAllTestData()`:

```dart
await _generateDriversData(directory, 50);      // Change count here
await _generateFleetOwnersData(directory, 30);  // Change count here
// ... etc
```

### Add New Fields
1. Update the appropriate form field model (`SmartRegistrationFormFields`)
2. Add field generation logic in the data generator
3. Update Firestore conversion if needed

### Modify Data Sources
Update the data arrays in `RegistrationTestDataGenerator`:

```dart
final List<String> _cities = [
  'Mumbai', 'Delhi', 'Bangalore',
  // Add more cities
];
```

## 🚨 Important Notes

### Data Characteristics
- All phone numbers use valid Indian format (+91 prefix)
- Email domains include common providers plus @abta.com
- Addresses follow Indian address format
- License numbers follow state-specific patterns
- GST numbers follow correct format structure

### Verification Status Distribution
- 60% verified users
- 30% pending verification
- 10% in review

### Multi-Role Logic
- Fleet Owner + Broker combinations
- Fleet Owner + Transporter combinations
- Broker + Transporter combinations
- All three roles combined

## 🔄 Integration with Existing System

### TestDataManager Integration
The generated data works with the existing `TestDataManager`:

```dart
// Clear existing test data
await TestDataManager.to.clearAllTestUsers();

// Upload new registration data
await setupRegistrationTestData();

// Verify upload
final stats = await TestDataManager.to.getUserStats();
print('Total users: ${stats['total']}');
```

### UserDatabaseService Compatibility
The data structure is compatible with `UserDatabaseService` methods:

```dart
// Search works out of the box
final drivers = await UserDatabaseService.to.searchUsersByRole('driver');
final verified = await UserDatabaseService.to.getVerifiedUsers();
```

## 🎯 Use Cases

1. **Development Testing** - Realistic data for UI/UX testing
2. **Search Testing** - Comprehensive data for search functionality
3. **Performance Testing** - Large dataset for performance optimization
4. **Demo Purposes** - Professional demo data for presentations
5. **Integration Testing** - Full registration flow testing

## 🔒 Security Notes

- All generated data is clearly marked as test data (`isTestData: true`)
- Uses realistic but fake personal information
- Can be easily identified and removed in production
- Follows GDPR-compliant practices for test data

## 📈 Analytics

The system provides built-in analytics:

```dart
// View analytics document
FirebaseFirestore.instance
    .collection('analytics')
    .doc('registration_test_data')
    .get();
```

Analytics include:
- Upload timestamp
- Data source information
- User type distribution
- Field structure documentation
- Generation metadata

---

## 🆘 Troubleshooting

### Common Issues

1. **Firebase not initialized**: Ensure Firebase is properly configured
2. **Permission denied**: Check Firestore security rules
3. **Data generation fails**: Verify script permissions
4. **Upload fails**: Check network connectivity and Firebase configuration

### Debug Mode
Add debug logging by setting environment variables:
```bash
export ABTA_DEBUG=true
dart run scripts/setup_registration_test_data.dart
```

---

*Generated on: $(date)*
*Version: 1.0*
*Contact: ABTA Development Team* 