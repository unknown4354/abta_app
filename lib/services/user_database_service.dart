import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import '../models/user_type.dart';
import 'dart:math';

class UserDatabaseService extends GetxService {
  static UserDatabaseService get to => Get.find();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Cache for user data
  final RxList<Map<String, dynamic>> _cachedUsers =
      <Map<String, dynamic>>[].obs;
  final RxBool _isLoading = false.obs;
  final RxString _lastError = ''.obs;

  // Getters
  List<Map<String, dynamic>> get cachedUsers => _cachedUsers;
  bool get isLoading => _isLoading.value;
  String get lastError => _lastError.value;

  /// Fetch all active users from Firestore with pagination
  Future<List<Map<String, dynamic>>> getAllUsers({int limit = 50}) async {
    _isLoading.value = true;
    _lastError.value = '';

    try {
      debugPrint('Starting getAllUsers query with limit: $limit...');

      // Use pagination to avoid loading too much data at once
      final querySnapshot = await _firestore
          .collection('users')
          .where('isActive', isEqualTo: true)
          .limit(limit)
          .get();

      debugPrint(
          'Query completed, found ${querySnapshot.docs.length} documents');

      final users = querySnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id; // Ensure ID is included
        return data;
      }).toList();

      _cachedUsers.assignAll(users);
      debugPrint('Fetched ${users.length} active users from Firestore');
      return users;
    } catch (e) {
      _lastError.value = 'Error fetching users: ${e.toString()}';
      debugPrint('Error fetching users: $e');
      return [];
    } finally {
      _isLoading.value = false;
    }
  }

  /// Fetch users by specific user type (supports multiple roles)
  Future<List<Map<String, dynamic>>> getUsersByType(UserType userType) async {
    _isLoading.value = true;
    _lastError.value = '';

    try {
      debugPrint('Querying Firestore for userType: ${userType.toString()}');

      // Query for users with multiple roles support
      final List<Map<String, dynamic>> allUsers = [];

      // Query 1: Users with this role in their userRoles array
      try {
        final multiRoleQuery = await _firestore
            .collection('users')
            .where('isActive', isEqualTo: true)
            .where('userRoles', arrayContains: userType.toString())
            .get();

        for (var doc in multiRoleQuery.docs) {
          final data = doc.data();
          data['id'] = doc.id;
          allUsers.add(data);
        }

        debugPrint(
            'Found ${multiRoleQuery.docs.length} users with multiple roles containing ${userType.displayName}');
      } catch (e) {
        debugPrint('Error querying multiple roles: $e');
      }

      // Query 2: Users with this as their primary userType (for backward compatibility)
      try {
        final singleRoleQuery = await _firestore
            .collection('users')
            .where('isActive', isEqualTo: true)
            .where('userType', isEqualTo: userType.toString())
            .get();

        for (var doc in singleRoleQuery.docs) {
          final data = doc.data();
          data['id'] = doc.id;

          // Avoid duplicates (users already found in first query)
          if (!allUsers.any((user) => user['id'] == data['id'])) {
            allUsers.add(data);
          }
        }

        debugPrint(
            'Found ${singleRoleQuery.docs.length} users with primary role ${userType.displayName}');
      } catch (e) {
        debugPrint('Error querying primary role: $e');
      }

      debugPrint(
          'Total found: ${allUsers.length} users of type ${userType.displayName}');

      for (var user in allUsers) {
        debugPrint('User: ${user['name']} - Roles: ${user['userRoles'] ?? [
              user['userType']
            ]}');
      }

      return allUsers;
    } catch (e) {
      _lastError.value = 'Error fetching users by type: ${e.toString()}';
      debugPrint('Error fetching users by type: $e');
      debugPrint('Full error details: ${e.runtimeType}');
      return [];
    } finally {
      _isLoading.value = false;
    }
  }

  /// Search users by query string
  Future<List<Map<String, dynamic>>> searchUsers(String query,
      {UserType? userType}) async {
    _isLoading.value = true;
    _lastError.value = '';

    try {
      Query firestoreQuery =
          _firestore.collection('users').where('isActive', isEqualTo: true);

      // Add user type filter if specified
      if (userType != null) {
        firestoreQuery =
            firestoreQuery.where('userType', isEqualTo: userType.toString());
      }

      final querySnapshot =
          await firestoreQuery.orderBy('createdAt', descending: true).get();

      List<Map<String, dynamic>> users = querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();

      // Apply text-based filtering on the client side
      if (query.isNotEmpty) {
        final lowercaseQuery = query.toLowerCase();
        users = users.where((user) {
          final name = (user['name'] ?? '').toString().toLowerCase();
          final email = (user['email'] ?? '').toString().toLowerCase();
          final phone = (user['phoneNumber'] ?? '').toString().toLowerCase();

          return name.contains(lowercaseQuery) ||
              email.contains(lowercaseQuery) ||
              phone.contains(lowercaseQuery);
        }).toList();
      }

      debugPrint('Search returned ${users.length} users');
      return users;
    } catch (e) {
      _lastError.value = 'Error searching users: ${e.toString()}';
      debugPrint('Error searching users: $e');
      return [];
    } finally {
      _isLoading.value = false;
    }
  }

  /// Get users with pagination
  Future<List<Map<String, dynamic>>> getUsersWithPagination({
    UserType? userType,
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    _isLoading.value = true;
    _lastError.value = '';

    try {
      Query query =
          _firestore.collection('users').where('isActive', isEqualTo: true);

      if (userType != null) {
        query = query.where('userType', isEqualTo: userType.toString());
      }

      query = query.orderBy('createdAt', descending: true).limit(limit);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final querySnapshot = await query.get();

      final users = querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        data['_lastDocument'] = doc; // Store for pagination
        return data;
      }).toList();

      debugPrint('Fetched ${users.length} users with pagination');
      return users;
    } catch (e) {
      _lastError.value = 'Error fetching paginated users: ${e.toString()}';
      debugPrint('Error fetching paginated users: $e');
      return [];
    } finally {
      _isLoading.value = false;
    }
  }

  /// Get user statistics by type
  Future<Map<UserType, int>> getUserStatsByType() async {
    try {
      final stats = <UserType, int>{};

      for (UserType type in UserType.values) {
        final snapshot = await _firestore
            .collection('users')
            .where('isActive', isEqualTo: true)
            .where('userType', isEqualTo: type.toString())
            .count()
            .get();

        stats[type] = snapshot.count ?? 0;
      }

      return stats;
    } catch (e) {
      debugPrint('Error fetching user stats: $e');
      return {};
    }
  }

  /// Transform Firestore user data to display format
  Map<String, dynamic> transformUserForDisplay(Map<String, dynamic> userData) {
    try {
      // Parse primary userType from string
      UserType? primaryUserType;
      if (userData['userType'] != null) {
        final userTypeString = userData['userType'].toString();
        primaryUserType = UserType.values.firstWhere(
          (type) => type.toString() == userTypeString,
          orElse: () => UserType.driver,
        );
      }

      // Parse multiple user roles
      UserRoles userRoles = UserRoles({});
      if (userData['userRoles'] != null && userData['userRoles'] is List) {
        userRoles =
            UserRoles.fromStringList(List<String>.from(userData['userRoles']));
      } else if (primaryUserType != null) {
        // Fallback to single role for backward compatibility
        userRoles = UserRoles.single(primaryUserType);
      }

      // Create standardized display data
      final displayData = <String, dynamic>{
        'id': userData['id'],
        'name': userData['name'] ?? 'Unknown User',
        'email': userData['email'] ?? '',
        'phone': userData['phoneNumber'] ?? '',
        'userType': primaryUserType?.toString() ?? UserType.driver.toString(),
        'userRoles': userData['userRoles'] ?? [primaryUserType?.toString()],
        'userTypeDisplay': userRoles.shortDisplayString,
        'allRoles': userRoles.displayString,
        'hasMultipleRoles': userRoles.hasMultipleRoles,
        'location': _extractLocation(userData),
        'verified': userData['phoneVerified'] == true ||
            userData['emailVerified'] == true,
        'rating': _generateRating(userData),
        'joinedDate': _parseDateTime(userData['createdAt']),
        'lastActive': _parseDateTime(userData['lastLogin']),
        'specificFields': userData['specificFields'] ?? {},
        'isActive': userData['isActive'] ?? true,
      };

      // Add user type specific fields for all roles
      for (UserType role in userRoles.rolesList) {
        displayData.addAll(_addUserTypeSpecificFields(userData, role));
      }

      return displayData;
    } catch (e) {
      debugPrint('Error transforming user data: $e');
      return userData; // Return original data if transformation fails
    }
  }

  /// Extract location from user data
  String _extractLocation(Map<String, dynamic> userData) {
    // Try to get location from various possible fields
    if (userData['location'] != null) return userData['location'].toString();
    if (userData['city'] != null) return userData['city'].toString();
    if (userData['address'] != null) return userData['address'].toString();

    // Try to extract from specific fields
    final specificFields = userData['specificFields'] as Map<String, dynamic>?;
    if (specificFields != null) {
      if (specificFields['location'] != null) {
        return specificFields['location'].toString();
      }
      if (specificFields['city'] != null) {
        return specificFields['city'].toString();
      }
      if (specificFields['address'] != null) {
        return specificFields['address'].toString();
      }
    }

    return 'Location not specified';
  }

  /// Generate a rating based on user activity
  double _generateRating(Map<String, dynamic> userData) {
    // Base rating
    double rating = 3.0;

    // Boost for verified users
    if (userData['phoneVerified'] == true) rating += 0.5;
    if (userData['emailVerified'] == true) rating += 0.3;

    // Boost for active users
    final lastLogin = _parseDateTime(userData['lastLogin']);
    if (lastLogin != null) {
      final daysSinceLogin = DateTime.now().difference(lastLogin).inDays;
      if (daysSinceLogin < 7) {
        rating += 0.4;
      } else if (daysSinceLogin < 30) {
        rating += 0.2;
      }
    }

    // Cap at 5.0
    return rating > 5.0 ? 5.0 : rating;
  }

  /// Parse datetime from Firestore timestamp
  DateTime? _parseDateTime(dynamic timestamp) {
    try {
      if (timestamp == null) return null;
      if (timestamp is Timestamp) return timestamp.toDate();
      if (timestamp is String) return DateTime.parse(timestamp);
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Add user type specific fields for display
  Map<String, dynamic> _addUserTypeSpecificFields(
      Map<String, dynamic> userData, UserType userType) {
    final specificFields =
        userData['specificFields'] as Map<String, dynamic>? ?? {};
    final additionalFields = <String, dynamic>{};

    switch (userType) {
      case UserType.driver:
        additionalFields['vehicleType'] =
            specificFields['Vehicle Type'] ?? 'Not specified';
        additionalFields['licenseNumber'] =
            specificFields['License Number'] ?? 'Not provided';
        additionalFields['vehicleRegistration'] =
            specificFields['Vehicle Registration Number'] ?? 'Not provided';
        break;

      case UserType.fleetOwner:
        additionalFields['companyName'] =
            specificFields['Company Name'] ?? 'Not specified';
        additionalFields['fleetSize'] = specificFields['Fleet Size'] ?? '0';
        additionalFields['businessRegistration'] =
            specificFields['Business Registration Number'] ?? 'Not provided';
        break;

      case UserType.broker:
        additionalFields['brokerLicense'] =
            specificFields['Broker License Number'] ?? 'Not provided';
        additionalFields['operatingAreas'] =
            specificFields['Areas of Operation'] ?? 'Not specified';
        additionalFields['experience'] =
            specificFields['Years of Experience'] ?? '0';
        break;

      case UserType.transporter:
        additionalFields['companyName'] =
            specificFields['Company Name'] ?? 'Not specified';
        additionalFields['transportLicense'] =
            specificFields['Transport License Number'] ?? 'Not provided';
        additionalFields['serviceAreas'] =
            specificFields['Service Areas'] ?? 'Not specified';
        break;
    }

    return additionalFields;
  }

  /// Clear cache
  void clearCache() {
    _cachedUsers.clear();
  }

  /// Refresh cache
  Future<void> refreshCache() async {
    await getAllUsers();
  }

  /// Test Firestore connectivity
  Future<bool> testConnection() async {
    try {
      debugPrint('Testing Firestore connection...');

      // Try to access the users collection
      final testQuery = await _firestore.collection('users').limit(1).get();
      debugPrint(
          'Connection test successful. Found ${testQuery.docs.length} documents');

      if (testQuery.docs.isNotEmpty) {
        final doc = testQuery.docs.first;
        debugPrint('Sample document: ${doc.id} - ${doc.data()}');
      }

      return true;
    } catch (e) {
      debugPrint('Connection test failed: $e');
      return false;
    }
  }

  /// Create a test user (for development)
  Future<void> createTestUser() async {
    try {
      debugPrint('Creating test user...');

      final testUserData = {
        'name': 'Test User',
        'email': 'test@example.com',
        'phoneNumber': '+91 9876543210',
        'userType': 'UserType.driver',
        'specificFields': {
          'Vehicle Type': 'Heavy Truck',
          'License Number': 'DL12345678',
          'Vehicle Registration Number': 'MH01AB1234',
        },
        'isActive': true,
        'phoneVerified': true,
        'emailVerified': false,
        'createdAt': FieldValue.serverTimestamp(),
        'lastLogin': FieldValue.serverTimestamp(),
      };

      final docRef = await _firestore.collection('users').add(testUserData);
      debugPrint('Test user created with ID: ${docRef.id}');
    } catch (e) {
      debugPrint('Error creating test user: $e');
    }
  }

  /// Create multiple test users for fleet owners, brokers, and transporters
  Future<void> createTestUsersForAllTypes({
    int fleetOwnersCount = 10,
    int brokersCount = 10,
    int transportersCount = 10,
  }) async {
    try {
      debugPrint('Creating test users for all types...');

      final batch = _firestore.batch();
      int totalCreated = 0;

      // Create fleet owners
      debugPrint('Creating $fleetOwnersCount fleet owners...');
      await _createTestUsersForType(UserType.fleetOwner, fleetOwnersCount,
          batch: batch);
      totalCreated += fleetOwnersCount;

      // Create brokers
      debugPrint('Creating $brokersCount brokers...');
      await _createTestUsersForType(UserType.broker, brokersCount,
          batch: batch);
      totalCreated += brokersCount;

      // Create transporters
      debugPrint('Creating $transportersCount transporters...');
      await _createTestUsersForType(UserType.transporter, transportersCount,
          batch: batch);
      totalCreated += transportersCount;

      // Commit all users in a single batch
      await batch.commit();

      debugPrint('Successfully created $totalCreated test users:');
      debugPrint('- Fleet Owners: $fleetOwnersCount');
      debugPrint('- Brokers: $brokersCount');
      debugPrint('- Transporters: $transportersCount');

      // Clear cache to ensure fresh data
      clearCache();
    } catch (e) {
      debugPrint('Error creating test users: $e');
      rethrow;
    }
  }

  /// Create test users for a specific user type
  Future<void> createTestUsersForType(UserType userType, int count) async {
    try {
      debugPrint('Creating $count test users for ${userType.displayName}...');

      final batch = _firestore.batch();
      await _createTestUsersForType(userType, count, batch: batch);
      await batch.commit();

      debugPrint(
          'Successfully created $count ${userType.displayName} test users');
      clearCache();
    } catch (e) {
      debugPrint('Error creating test users for ${userType.displayName}: $e');
      rethrow;
    }
  }

  /// Private method to add test users to a batch
  Future<void> _createTestUsersForType(
    UserType userType,
    int count, {
    WriteBatch? batch,
  }) async {
    final useBatch = batch ?? _firestore.batch();

    // Import demo data service here to avoid circular dependencies
    final demoData = _getDemoDataForUserType(userType, count);

    for (int i = 0; i < count; i++) {
      final demoUser = demoData[i];
      final userRef = _firestore.collection('users').doc();

      final userData = _convertDemoDataToUserData(demoUser, userType);
      useBatch.set(userRef, userData);
    }

    // If no external batch was provided, commit immediately
    if (batch == null) {
      await useBatch.commit();
    }
  }

  /// Convert demo data to Firestore user data format
  Map<String, dynamic> _convertDemoDataToUserData(
      Map<String, dynamic> demoData, UserType userType) {
    final baseUserData = {
      'name': demoData['name'] ?? 'Unknown User',
      'email': demoData['email'] ??
          '${demoData['name']?.toString().toLowerCase().replaceAll(' ', '')}@example.com',
      'phoneNumber': demoData['phone'] ?? '+91 9876543210',
      'userType': userType.toString(),
      'isActive': true,
      'phoneVerified': demoData['verified'] ?? false,
      'emailVerified': demoData['verified'] ?? false,
      'createdAt': FieldValue.serverTimestamp(),
      'lastLogin': FieldValue.serverTimestamp(),
      'location': demoData['location'] ?? '',
      'rating': demoData['rating'] ?? 3.0,
    };

    // Add user-type specific fields
    switch (userType) {
      case UserType.fleetOwner:
        baseUserData['specificFields'] = {
          'Company Name': demoData['name'] ?? 'Unknown Company',
          'Fleet Size': demoData['fleetSize']?.toString() ?? '0',
          'Business Registration Number': demoData['gstNumber'] ?? 'N/A',
        };
        break;

      case UserType.broker:
        baseUserData['specificFields'] = {
          'Broker License Number': demoData['licenseNumber'] ?? 'BR000000',
          'Areas of Operation':
              (demoData['operatingAreas'] as List?)?.join(', ') ?? 'Pan India',
          'Years of Experience': demoData['experience']?.toString() ?? '1',
        };
        break;

      case UserType.transporter:
        baseUserData['specificFields'] = {
          'Company Name': demoData['name'] ?? 'Unknown Transport',
          'Transport License Number': demoData['licenseNumber'] ?? 'TR000000',
          'Service Areas':
              (demoData['serviceAreas'] as List?)?.join(', ') ?? 'Pan India',
        };
        break;

      case UserType.driver:
        baseUserData['specificFields'] = {
          'Vehicle Registration Number': 'MH01AB${DateTime.now().millisecond}',
          'License Number': demoData['licenseNumber'] ?? 'DL12345678',
          'Vehicle Type': demoData['vehicleType'] ?? 'Heavy Truck',
        };
        break;
    }

    return baseUserData;
  }

  /// Get demo data for user type (avoiding import conflicts)
  List<Map<String, dynamic>> _getDemoDataForUserType(
      UserType userType, int count) {
    // We'll use a simplified version here to avoid import conflicts
    final Random random = Random();
    final cities = [
      'Mumbai, Maharashtra',
      'Delhi, Delhi',
      'Bangalore, Karnataka',
      'Chennai, Tamil Nadu',
      'Pune, Maharashtra',
      'Ahmedabad, Gujarat',
      'Hyderabad, Telangana',
      'Jaipur, Rajasthan',
    ];

    final firstNames = [
      'Rajesh',
      'Suresh',
      'Amit',
      'Ravi',
      'Sanjay',
      'Anil',
      'Manoj',
      'Vinod'
    ];
    final lastNames = [
      'Kumar',
      'Patel',
      'Singh',
      'Sharma',
      'Gupta',
      'Verma',
      'Yadav',
      'Reddy'
    ];
    final companyPrefixes = [
      'Trans',
      'Express',
      'Rapid',
      'Swift',
      'Global',
      'Metro',
      'Highway'
    ];
    final companySuffixes = [
      'Logistics',
      'Transport',
      'Cargo',
      'Express',
      'Solutions',
      'Services'
    ];

    return List.generate(count, (index) {
      final firstName = firstNames[random.nextInt(firstNames.length)];
      final lastName = lastNames[random.nextInt(lastNames.length)];
      final companyPrefix =
          companyPrefixes[random.nextInt(companyPrefixes.length)];
      final companySuffix =
          companySuffixes[random.nextInt(companySuffixes.length)];

      switch (userType) {
        case UserType.fleetOwner:
          return {
            'name': '$companyPrefix $companySuffix Pvt Ltd',
            'email':
                '${companyPrefix.toLowerCase()}${companySuffix.toLowerCase()}$index@example.com',
            'phone': '+91${random.nextInt(900000000) + 7000000000}',
            'location': cities[random.nextInt(cities.length)],
            'rating': 3.0 + random.nextDouble() * 2.0,
            'verified': random.nextBool(),
            'fleetSize': random.nextInt(50) + 5,
            'gstNumber':
                '27AAAAA${random.nextInt(9999)}A1Z${random.nextInt(99)}',
            'experience': random.nextInt(15) + 1,
          };

        case UserType.broker:
          return {
            'name': '$companyPrefix Brokers',
            'email': '${companyPrefix.toLowerCase()}brokers$index@example.com',
            'phone': '+91${random.nextInt(900000000) + 7000000000}',
            'location': cities[random.nextInt(cities.length)],
            'rating': 3.0 + random.nextDouble() * 2.0,
            'verified': random.nextBool(),
            'licenseNumber':
                'BR${random.nextInt(999999).toString().padLeft(6, '0')}',
            'operatingAreas': [
              cities[random.nextInt(cities.length)],
              cities[random.nextInt(cities.length)]
            ],
            'experience': random.nextInt(20) + 1,
          };

        case UserType.transporter:
          return {
            'name': '$companyPrefix $companySuffix Transport',
            'email':
                '${companyPrefix.toLowerCase()}transport$index@example.com',
            'phone': '+91${random.nextInt(900000000) + 7000000000}',
            'location': cities[random.nextInt(cities.length)],
            'rating': 3.0 + random.nextDouble() * 2.0,
            'verified': random.nextBool(),
            'licenseNumber':
                'TR${random.nextInt(999999).toString().padLeft(6, '0')}',
            'serviceAreas': [cities[random.nextInt(cities.length)]],
            'experience': random.nextInt(18) + 1,
          };

        case UserType.driver:
          return {
            'name': '$firstName $lastName',
            'email':
                '${firstName.toLowerCase()}${lastName.toLowerCase()}$index@example.com',
            'phone': '+91${random.nextInt(900000000) + 7000000000}',
            'location': cities[random.nextInt(cities.length)],
            'rating': 3.0 + random.nextDouble() * 2.0,
            'verified': random.nextBool(),
            'licenseNumber':
                'DL${random.nextInt(99999999).toString().padLeft(8, '0')}',
            'vehicleType': [
              'Heavy Truck',
              'Medium Truck',
              'Container'
            ][random.nextInt(3)],
            'experience': random.nextInt(15) + 1,
          };
      }
    });
  }
}
