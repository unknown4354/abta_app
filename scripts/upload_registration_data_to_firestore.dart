import 'dart:io';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  print('🚀 ABTA Registration Data Firestore Uploader');
  print('==============================================');

  // Initialize Firebase
  await Firebase.initializeApp();

  final uploader = FirestoreDataUploader();

  // Upload all registration test data
  await uploader.uploadAllRegistrationData();

  print('\n✅ All registration data uploaded to Firestore successfully!');
}

class FirestoreDataUploader {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> uploadAllRegistrationData() async {
    final dataDirectory = Directory('registration_test_data');

    if (!await dataDirectory.exists()) {
      print('❌ Error: registration_test_data directory not found!');
      print('💡 Please run create_registration_test_data.dart first.');
      return;
    }

    // Upload each user type
    await _uploadUserTypeData('drivers_registration_data.json', 'drivers');
    await _uploadUserTypeData(
        'fleet_owners_registration_data.json', 'fleet_owners');
    await _uploadUserTypeData('brokers_registration_data.json', 'brokers');
    await _uploadUserTypeData(
        'transporters_registration_data.json', 'transporters');
    await _uploadUserTypeData(
        'multi_role_registration_data.json', 'multi_role_users');

    // Create analytics document
    await _createAnalyticsDocument();

    print('\n📊 Upload Summary:');
    await _printFirestoreStats();
  }

  Future<void> _uploadUserTypeData(String filename, String userType) async {
    try {
      final file = File('registration_test_data/$filename');

      if (!await file.exists()) {
        print('⚠️ Warning: $filename not found, skipping...');
        return;
      }

      print('📤 Uploading $userType data...');

      final jsonContent = await file.readAsString();
      final data = json.decode(jsonContent);
      final registrations = data['registrations'] as List;

      final batch = _firestore.batch();
      int batchCount = 0;
      int totalUploaded = 0;

      for (var registration in registrations) {
        final userDoc = _firestore.collection('users').doc();
        final userData = _convertToFirestoreFormat(registration);

        batch.set(userDoc, userData);
        batchCount++;

        // Firestore batch limit is 500 operations
        if (batchCount >= 500) {
          await batch.commit();
          totalUploaded += batchCount;
          print('   ✅ Uploaded $totalUploaded users so far...');
          batchCount = 0;
        }

        // Also add to specific user type collection for easy querying
        final typeDoc = _firestore.collection(userType).doc(userDoc.id);
        batch.set(typeDoc, userData);
        batchCount++;

        if (batchCount >= 500) {
          await batch.commit();
          totalUploaded += batchCount;
          print('   ✅ Uploaded $totalUploaded entries so far...');
          batchCount = 0;
        }
      }

      // Commit remaining operations
      if (batchCount > 0) {
        await batch.commit();
        totalUploaded += batchCount;
      }

      print(
          '   ✅ Successfully uploaded ${registrations.length} $userType registrations');
    } catch (e) {
      print('   ❌ Error uploading $userType: $e');
    }
  }

  Map<String, dynamic> _convertToFirestoreFormat(
      Map<String, dynamic> registration) {
    final firestoreData = Map<String, dynamic>.from(registration);

    // Convert string dates to Firestore Timestamps
    final dateFields = ['createdAt', 'lastLogin', 'registrationCompletedAt'];

    for (String field in dateFields) {
      if (firestoreData[field] != null) {
        try {
          final dateTime = DateTime.parse(firestoreData[field]);
          firestoreData[field] = Timestamp.fromDate(dateTime);
        } catch (e) {
          print(
              '⚠️ Warning: Could not parse date field $field: ${firestoreData[field]}');
        }
      }
    }

    // Add Firestore-specific metadata
    firestoreData['uploadedAt'] = FieldValue.serverTimestamp();
    firestoreData['source'] = 'registration_test_data';
    firestoreData['isTestData'] = true;

    // Ensure proper data types
    if (firestoreData['rating'] is String) {
      try {
        firestoreData['rating'] = double.parse(firestoreData['rating']);
      } catch (e) {
        firestoreData['rating'] = 3.0;
      }
    }

    if (firestoreData['totalTrips'] is String) {
      try {
        firestoreData['totalTrips'] = int.parse(firestoreData['totalTrips']);
      } catch (e) {
        firestoreData['totalTrips'] = 0;
      }
    }

    // Convert number strings to integers where appropriate
    final intFields = [
      'yearsInTransport',
      'drivingExperience',
      'numberOfTrucks',
      'maxLoadCapacity'
    ];

    for (String field in intFields) {
      if (firestoreData[field] is String) {
        try {
          firestoreData[field] = int.parse(firestoreData[field]);
        } catch (e) {
          // Keep as string if conversion fails
        }
      }
    }

    return firestoreData;
  }

  Future<void> _createAnalyticsDocument() async {
    try {
      print('📊 Creating analytics document...');

      final analyticsData = {
        'lastDataUpload': FieldValue.serverTimestamp(),
        'dataSource': 'registration_test_data_generator',
        'uploadVersion': '1.0',
        'totalRegistrations': 140,
        'userTypeCounts': {
          'drivers': 50,
          'fleetOwners': 30,
          'brokers': 25,
          'transporters': 20,
          'multiRoleUsers': 15,
        },
        'dataStructure': {
          'commonFields': [
            'fullName',
            'phoneNumber',
            'email',
            'languagesSpoken',
            'yearsInTransport',
            'reference1Name',
            'reference1Contact',
            'reference2Name',
            'reference2Contact'
          ],
          'registrationMetadata': [
            'registrationStep',
            'registrationCompletedAt',
            'documentsSubmitted',
            'verificationStatus',
            'isTestData',
            'uploadedAt'
          ]
        },
        'generatedAt': Timestamp.now(),
        'isActive': true
      };

      await _firestore
          .collection('analytics')
          .doc('registration_test_data')
          .set(analyticsData, SetOptions(merge: true));

      print('   ✅ Analytics document created successfully');
    } catch (e) {
      print('   ❌ Error creating analytics document: $e');
    }
  }

  Future<void> _printFirestoreStats() async {
    try {
      // Get user counts from Firestore
      final usersSnapshot = await _firestore.collection('users').get();
      final driversSnapshot = await _firestore.collection('drivers').get();
      final fleetOwnersSnapshot =
          await _firestore.collection('fleet_owners').get();
      final brokersSnapshot = await _firestore.collection('brokers').get();
      final transportersSnapshot =
          await _firestore.collection('transporters').get();
      final multiRoleSnapshot =
          await _firestore.collection('multi_role_users').get();

      print('   📋 Users Collection: ${usersSnapshot.docs.length} documents');
      print(
          '   🚛 Drivers Collection: ${driversSnapshot.docs.length} documents');
      print(
          '   🏢 Fleet Owners Collection: ${fleetOwnersSnapshot.docs.length} documents');
      print(
          '   🤝 Brokers Collection: ${brokersSnapshot.docs.length} documents');
      print(
          '   📦 Transporters Collection: ${transportersSnapshot.docs.length} documents');
      print(
          '   🔄 Multi-Role Collection: ${multiRoleSnapshot.docs.length} documents');

      // Get verification status counts
      final verifiedUsers = await _firestore
          .collection('users')
          .where('verificationStatus', isEqualTo: 'verified')
          .get();

      final pendingUsers = await _firestore
          .collection('users')
          .where('verificationStatus', isEqualTo: 'pending')
          .get();

      print('   ✅ Verified Users: ${verifiedUsers.docs.length}');
      print('   ⏳ Pending Verification: ${pendingUsers.docs.length}');
    } catch (e) {
      print('   ❌ Error getting Firestore stats: $e');
    }
  }

  // Helper method to create search indices
  Future<void> createSearchIndices() async {
    try {
      print('🔍 Creating search indices...');

      // Create a search index document
      final searchIndexData = {
        'createdAt': FieldValue.serverTimestamp(),
        'indices': {
          'usersByLocation': {
            'collection': 'users',
            'field': 'location',
            'type': 'text'
          },
          'usersByRole': {
            'collection': 'users',
            'field': 'selectedRoles',
            'type': 'array'
          },
          'usersByVerificationStatus': {
            'collection': 'users',
            'field': 'verificationStatus',
            'type': 'string'
          },
          'usersByLanguages': {
            'collection': 'users',
            'field': 'languagesSpoken',
            'type': 'array'
          }
        }
      };

      await _firestore
          .collection('search_indices')
          .doc('user_indices')
          .set(searchIndexData);

      print('   ✅ Search indices created successfully');
    } catch (e) {
      print('   ❌ Error creating search indices: $e');
    }
  }

  // Helper method to create sample queries document
  Future<void> createSampleQueries() async {
    try {
      print('📝 Creating sample queries document...');

      final sampleQueries = {
        'createdAt': FieldValue.serverTimestamp(),
        'queries': {
          'getAllDrivers': {
            'description': 'Get all drivers',
            'collection': 'users',
            'where': [
              {
                'field': 'selectedRoles',
                'operator': 'array-contains',
                'value': 'driver'
              }
            ]
          },
          'getVerifiedFleetOwners': {
            'description': 'Get verified fleet owners',
            'collection': 'users',
            'where': [
              {
                'field': 'selectedRoles',
                'operator': 'array-contains',
                'value': 'fleetOwner'
              },
              {
                'field': 'verificationStatus',
                'operator': '==',
                'value': 'verified'
              }
            ]
          },
          'getBrokersByLocation': {
            'description': 'Get brokers by location',
            'collection': 'users',
            'where': [
              {
                'field': 'selectedRoles',
                'operator': 'array-contains',
                'value': 'broker'
              },
              {'field': 'location', 'operator': '>=', 'value': 'Mumbai'}
            ]
          },
          'getMultiRoleUsers': {
            'description': 'Get users with multiple roles',
            'collection': 'users',
            'where': [
              {
                'field': 'selectedRoles',
                'operator': 'array-contains-any',
                'value': ['fleetOwner', 'broker', 'transporter']
              }
            ]
          }
        }
      };

      await _firestore
          .collection('sample_queries')
          .doc('registration_queries')
          .set(sampleQueries);

      print('   ✅ Sample queries document created successfully');
    } catch (e) {
      print('   ❌ Error creating sample queries: $e');
    }
  }
}

// Extension to run additional setup
extension FirestoreSetup on FirestoreDataUploader {
  Future<void> setupCompleteFirestore() async {
    await uploadAllRegistrationData();
    await createSearchIndices();
    await createSampleQueries();

    print('\n🎉 Complete Firestore setup finished!');
    print('📋 Your database now contains:');
    print('   • 140 test user registrations');
    print('   • Organized collections by user type');
    print('   • Search indices for efficient querying');
    print('   • Sample query templates');
    print('   • Analytics and metadata documents');
  }
}
