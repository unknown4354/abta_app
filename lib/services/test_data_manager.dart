import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_type.dart';
import 'user_database_service.dart';

class TestDataManager extends GetxService {
  static TestDataManager get to => Get.find();

  late final UserDatabaseService _userDatabaseService;

  @override
  void onInit() {
    super.onInit();
    // Initialize UserDatabaseService lazily
    _userDatabaseService = Get.find<UserDatabaseService>();
  }

  /// Insert test users for all user types with default counts
  Future<void> insertDefaultTestUsers() async {
    try {
      debugPrint('🚀 Starting test data insertion...');

      await _userDatabaseService.createTestUsersForAllTypes(
        fleetOwnersCount: 15,
        brokersCount: 15,
        transportersCount: 15,
      );

      debugPrint('✅ Test data insertion completed successfully!');
      debugPrint('📊 Total users created: 45 (15 of each type)');
    } catch (e) {
      debugPrint('❌ Error inserting test data: $e');
      rethrow;
    }
  }

  /// Insert test users with custom counts
  Future<void> insertCustomTestUsers({
    int fleetOwners = 10,
    int brokers = 10,
    int transporters = 10,
  }) async {
    try {
      debugPrint('🚀 Starting custom test data insertion...');
      debugPrint('📋 Fleet Owners: $fleetOwners');
      debugPrint('📋 Brokers: $brokers');
      debugPrint('📋 Transporters: $transporters');

      await _userDatabaseService.createTestUsersForAllTypes(
        fleetOwnersCount: fleetOwners,
        brokersCount: brokers,
        transportersCount: transporters,
      );

      final total = fleetOwners + brokers + transporters;
      debugPrint('✅ Custom test data insertion completed!');
      debugPrint('📊 Total users created: $total');
    } catch (e) {
      debugPrint('❌ Error inserting custom test data: $e');
      rethrow;
    }
  }

  /// Insert test users for a specific user type only
  Future<void> insertTestUsersForType(UserType userType, int count) async {
    try {
      debugPrint(
          '🚀 Creating $count test users for ${userType.displayName}...');

      await _userDatabaseService.createTestUsersForType(userType, count);

      debugPrint(
          '✅ Successfully created $count ${userType.displayName} users!');
    } catch (e) {
      debugPrint('❌ Error creating ${userType.displayName} test users: $e');
      rethrow;
    }
  }

  /// Get user count statistics after insertion
  Future<Map<String, dynamic>> getUserStats() async {
    try {
      debugPrint('📊 Fetching user statistics...');

      final stats = await _userDatabaseService.getUserStatsByType();

      final result = {
        'fleetOwners': stats[UserType.fleetOwner] ?? 0,
        'brokers': stats[UserType.broker] ?? 0,
        'transporters': stats[UserType.transporter] ?? 0,
        'drivers': stats[UserType.driver] ?? 0,
      };

      final total =
          result.values.fold<int>(0, (sum, count) => sum + (count as int));
      result['total'] = total;

      debugPrint('📈 Current user statistics:');
      debugPrint('  Fleet Owners: ${result['fleetOwners']}');
      debugPrint('  Brokers: ${result['brokers']}');
      debugPrint('  Transporters: ${result['transporters']}');
      debugPrint('  Drivers: ${result['drivers']}');
      debugPrint('  Total: ${result['total']}');

      return result;
    } catch (e) {
      debugPrint('❌ Error fetching user statistics: $e');
      return {};
    }
  }

  /// Clear all test users (use with caution)
  Future<void> clearAllTestUsers() async {
    try {
      debugPrint('⚠️ WARNING: This will delete ALL users from the database!');
      debugPrint('🗑️ Starting user cleanup...');

      // Clear from all relevant collections
      await _clearCollection('users');
      await _clearCollection('drivers');
      await _clearCollection('brokers');
      await _clearCollection('transporters');
      await _clearCollection('fleet_owners');
      await _clearCollection('fleetOwners');
      await _clearCollection('reviews');
      await _clearCollection('userSessions');

      // Clear the cache as well
      _userDatabaseService.clearCache();

      debugPrint('✅ All user data cleared from database');
    } catch (e) {
      debugPrint('❌ Error clearing test users: $e');
      rethrow;
    }
  }

  /// Clear all documents from a specific collection
  Future<void> _clearCollection(String collectionName) async {
    try {
      final firestore = FirebaseFirestore.instance;
      final snapshot = await firestore.collection(collectionName).get();

      final batch = firestore.batch();
      int deleteCount = 0;

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
        deleteCount++;

        // Commit batch every 500 operations (Firestore limit)
        if (deleteCount % 500 == 0) {
          await batch.commit();
        }
      }

      // Commit remaining operations
      if (deleteCount % 500 != 0) {
        await batch.commit();
      }

      debugPrint('🗑️ Cleared $deleteCount documents from $collectionName');
    } catch (e) {
      debugPrint('⚠️ Error clearing collection $collectionName: $e');
    }
  }

  /// Quick method to populate database with sample data
  Future<void> populateDatabase() async {
    try {
      debugPrint('🎯 Quick database population starting...');

      // Check if we already have users
      final currentStats = await getUserStats();
      final totalUsers = currentStats['total'] ?? 0;

      if (totalUsers > 0) {
        debugPrint('📋 Database already contains $totalUsers users');
        debugPrint(
            '🤔 Do you want to add more users? Call insertCustomTestUsers() instead');
        return;
      }

      // Insert default test data
      await insertDefaultTestUsers();

      // Show final stats
      await getUserStats();

      debugPrint('🎉 Database population completed!');
    } catch (e) {
      debugPrint('❌ Error populating database: $e');
      rethrow;
    }
  }
}
