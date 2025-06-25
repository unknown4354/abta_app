import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import '../lib/services/test_data_manager.dart';
import '../lib/services/user_database_service.dart';

void main() async {
  print('🗑️ ABTA Test Data Cleanup Tool (Simple)');
  print('======================================');

  try {
    // Initialize Firebase
    await Firebase.initializeApp();
    print('✅ Firebase initialized');

    // Initialize GetX dependencies
    Get.put(UserDatabaseService());
    Get.put(TestDataManager());

    // Confirm deletion
    print('\n⚠️  WARNING: This will delete ALL test data from Firestore!');
    print('📋 This includes all users in all collections:');
    print('   • users');
    print('   • drivers');
    print('   • brokers');
    print('   • transporters');
    print('   • fleet_owners');
    print('   • reviews');
    print('   • userSessions');

    stdout.write('\n🤔 Are you sure you want to continue? (y/N): ');
    final response = stdin.readLineSync()?.toLowerCase();

    if (response == 'y' || response == 'yes') {
      print('\n🚀 Starting cleanup using TestDataManager...');

      final testDataManager = TestDataManager.to;
      await testDataManager.clearAllTestUsers();

      print('\n✅ All test data cleared successfully!');
      print('📊 Database is now empty of test data');
    } else {
      print('\n❌ Operation cancelled by user');
    }
  } catch (e) {
    print('\n❌ Error during cleanup: $e');
    exit(1);
  }
}
