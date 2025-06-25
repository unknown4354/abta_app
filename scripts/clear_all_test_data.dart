import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  print('🗑️ ABTA Test Data Cleanup Tool');
  print('==============================');

  // Initialize Firebase
  try {
    await Firebase.initializeApp();
    print('✅ Firebase initialized successfully');
  } catch (e) {
    print('❌ Failed to initialize Firebase: $e');
    exit(1);
  }

  final cleaner = TestDataCleaner();

  // Confirm deletion
  print('\n⚠️  WARNING: This will delete ALL test data from Firestore!');
  print('📋 This includes:');
  print('   • All users in "users" collection');
  print('   • All drivers in "drivers" collection');
  print('   • All fleet owners in "fleet_owners" collection');
  print('   • All brokers in "brokers" collection');
  print('   • All transporters in "transporters" collection');
  print('   • All multi-role users in "multi_role_users" collection');
  print('   • All reviews in "reviews" collection');
  print('   • All user sessions in "userSessions" collection');
  print('   • Analytics and metadata documents');

  stdout.write('\n🤔 Are you sure you want to continue? (y/N): ');
  final response = stdin.readLineSync()?.toLowerCase();

  if (response == 'y' || response == 'yes') {
    await cleaner.clearAllTestData();
    print('\n✅ All test data cleared successfully!');
  } else {
    print('\n❌ Operation cancelled.');
  }
}

class TestDataCleaner {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> clearAllTestData() async {
    print('\n🚀 Starting test data cleanup...');

    try {
      // Clear all main collections
      await _clearCollection('users');
      await _clearCollection('drivers');
      await _clearCollection('fleet_owners');
      await _clearCollection('fleetOwners'); // Legacy collection name
      await _clearCollection('brokers');
      await _clearCollection('transporters');
      await _clearCollection('multi_role_users');

      // Clear related collections
      await _clearCollection('reviews');
      await _clearCollection('userSessions');

      // Clear metadata collections
      await _clearCollection('analytics');
      await _clearCollection('search_indices');
      await _clearCollection('sample_queries');

      // Clear any test-specific documents
      await _clearTestDataDocuments();

      print('\n📊 Cleanup Summary:');
      await _printCollectionCounts();
    } catch (e) {
      print('❌ Error during cleanup: $e');
      rethrow;
    }
  }

  Future<void> _clearCollection(String collectionName) async {
    try {
      print('🗑️ Clearing collection: $collectionName...');

      final snapshot = await _firestore.collection(collectionName).get();

      if (snapshot.docs.isEmpty) {
        print('   📝 Collection $collectionName is already empty');
        return;
      }

      final batch = _firestore.batch();
      int deleteCount = 0;

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
        deleteCount++;

        // Commit batch every 500 operations (Firestore limit)
        if (deleteCount % 500 == 0) {
          await batch.commit();
          print('   🔄 Deleted $deleteCount documents so far...');
        }
      }

      // Commit remaining operations
      if (deleteCount % 500 != 0) {
        await batch.commit();
      }

      print('   ✅ Cleared $deleteCount documents from $collectionName');
    } catch (e) {
      print('   ⚠️ Error clearing collection $collectionName: $e');
    }
  }

  Future<void> _clearTestDataDocuments() async {
    try {
      print('🗑️ Clearing specific test data documents...');

      // Clear registration test data analytics
      await _firestore
          .collection('analytics')
          .doc('registration_test_data')
          .delete();

      // Clear search indices
      await _firestore
          .collection('search_indices')
          .doc('user_indices')
          .delete();

      // Clear sample queries
      await _firestore
          .collection('sample_queries')
          .doc('registration_queries')
          .delete();

      print('   ✅ Cleared test data documents');
    } catch (e) {
      print('   ⚠️ Error clearing test data documents: $e');
    }
  }

  Future<void> _printCollectionCounts() async {
    try {
      final collections = [
        'users',
        'drivers',
        'fleet_owners',
        'brokers',
        'transporters',
        'multi_role_users',
        'reviews',
        'userSessions'
      ];

      for (String collection in collections) {
        final snapshot = await _firestore.collection(collection).get();
        print('   📊 $collection: ${snapshot.docs.length} documents remaining');
      }
    } catch (e) {
      print('   ❌ Error getting collection counts: $e');
    }
  }

  // Alternative method to clear only test data (marked with isTestData: true)
  Future<void> clearOnlyTestData() async {
    print('\n🎯 Clearing only documents marked as test data...');

    try {
      final collections = [
        'users',
        'drivers',
        'fleet_owners',
        'brokers',
        'transporters'
      ];

      for (String collectionName in collections) {
        print('🔍 Checking $collectionName for test data...');

        final testDataQuery = await _firestore
            .collection(collectionName)
            .where('isTestData', isEqualTo: true)
            .get();

        if (testDataQuery.docs.isNotEmpty) {
          final batch = _firestore.batch();

          for (var doc in testDataQuery.docs) {
            batch.delete(doc.reference);
          }

          await batch.commit();
          print(
              '   ✅ Deleted ${testDataQuery.docs.length} test documents from $collectionName');
        } else {
          print('   📝 No test data found in $collectionName');
        }
      }
    } catch (e) {
      print('❌ Error clearing test data: $e');
      rethrow;
    }
  }
}
