import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../lib/services/firebase_service.dart';
import '../lib/services/user_database_service.dart';
import '../lib/services/test_data_manager.dart';
import '../lib/models/user_type.dart';

/// Standalone script to populate the database with test users
///
/// Usage:
/// flutter run scripts/populate_test_data.dart
///
/// Or programmatically from within the app:
/// await TestDataPopulator.populateDatabase();

class TestDataPopulator {
  static Future<void> populateDatabase({
    int fleetOwnersCount = 15,
    int brokersCount = 15,
    int transportersCount = 15,
    bool showProgress = true,
  }) async {
    try {
      if (showProgress) {
        print('🚀 Starting test data population...');
        print('📊 Fleet Owners: $fleetOwnersCount');
        print('📊 Brokers: $brokersCount');
        print('📊 Transporters: $transportersCount');
      }

      // Initialize Firebase if not already done
      if (!Get.isRegistered<FirebaseService>()) {
        final firebaseInitialized = await FirebaseService.initialize();
        if (!firebaseInitialized) {
          throw Exception('Failed to initialize Firebase');
        }
        Get.put(FirebaseService(), permanent: true);
      }

      // Initialize services if not already done
      if (!Get.isRegistered<UserDatabaseService>()) {
        Get.put(UserDatabaseService(), permanent: true);
      }

      if (!Get.isRegistered<TestDataManager>()) {
        Get.put(TestDataManager(), permanent: true);
      }

      final testDataManager = Get.find<TestDataManager>();

      // Create test users
      await testDataManager.insertCustomTestUsers(
        fleetOwners: fleetOwnersCount,
        brokers: brokersCount,
        transporters: transportersCount,
      );

      // Get final statistics
      final stats = await testDataManager.getUserStats();

      if (showProgress) {
        print('✅ Test data population completed successfully!');
        print('📈 Final user counts:');
        print('  Fleet Owners: ${stats['fleetOwners']}');
        print('  Brokers: ${stats['brokers']}');
        print('  Transporters: ${stats['transporters']}');
        print('  Truck Owners: ${stats['truckOwners']}');
        print('  Total: ${stats['total']}');
      }
    } catch (e) {
      if (showProgress) {
        print('❌ Error populating test data: $e');
      }
      rethrow;
    }
  }

  /// Quick population with default counts
  static Future<void> quickPopulate() async {
    await populateDatabase();
  }

  /// Populate only specific user type
  static Future<void> populateUserType(UserType userType, int count) async {
    try {
      print('🚀 Creating $count ${userType.displayName} test users...');

      // Initialize services if needed
      if (!Get.isRegistered<FirebaseService>()) {
        await FirebaseService.initialize();
        Get.put(FirebaseService(), permanent: true);
      }

      if (!Get.isRegistered<UserDatabaseService>()) {
        Get.put(UserDatabaseService(), permanent: true);
      }

      if (!Get.isRegistered<TestDataManager>()) {
        Get.put(TestDataManager(), permanent: true);
      }

      final testDataManager = Get.find<TestDataManager>();
      await testDataManager.insertTestUsersForType(userType, count);

      print('✅ Successfully created $count ${userType.displayName} users!');
    } catch (e) {
      print('❌ Error creating ${userType.displayName} test users: $e');
      rethrow;
    }
  }
}

/// Main function for standalone script execution
Future<void> main(List<String> args) async {
  try {
    print('🎯 ABTA Test Data Population Script');
    print('=====================================');

    // Parse command line arguments
    if (args.isNotEmpty) {
      switch (args[0].toLowerCase()) {
        case 'quick':
          await TestDataPopulator.quickPopulate();
          break;
        case 'fleet':
          final count = args.length > 1 ? int.tryParse(args[1]) ?? 10 : 10;
          await TestDataPopulator.populateUserType(UserType.fleetOwner, count);
          break;
        case 'brokers':
          final count = args.length > 1 ? int.tryParse(args[1]) ?? 10 : 10;
          await TestDataPopulator.populateUserType(UserType.broker, count);
          break;
        case 'transporters':
          final count = args.length > 1 ? int.tryParse(args[1]) ?? 10 : 10;
          await TestDataPopulator.populateUserType(UserType.transporter, count);
          break;
        case 'custom':
          final fleetCount = args.length > 1 ? int.tryParse(args[1]) ?? 10 : 10;
          final brokerCount =
              args.length > 2 ? int.tryParse(args[2]) ?? 10 : 10;
          final transporterCount =
              args.length > 3 ? int.tryParse(args[3]) ?? 10 : 10;
          await TestDataPopulator.populateDatabase(
            fleetOwnersCount: fleetCount,
            brokersCount: brokerCount,
            transportersCount: transporterCount,
          );
          break;
        default:
          _printUsage();
          exit(1);
      }
    } else {
      // Interactive mode
      await _interactiveMode();
    }

    print('🎉 Script completed successfully!');
    exit(0);
  } catch (e) {
    print('💥 Script failed: $e');
    exit(1);
  }
}

void _printUsage() {
  print('''
Usage:
  dart scripts/populate_test_data.dart [command] [options]

Commands:
  quick                    - Create 15 users of each type (default)
  fleet [count]           - Create specified number of fleet owners (default: 10)
  brokers [count]         - Create specified number of brokers (default: 10)
  transporters [count]    - Create specified number of transporters (default: 10)
  custom [fleet] [brokers] [transporters] - Create custom numbers

Examples:
  dart scripts/populate_test_data.dart quick
  dart scripts/populate_test_data.dart fleet 20
  dart scripts/populate_test_data.dart custom 25 15 30
''');
}

Future<void> _interactiveMode() async {
  print('\n🎮 Interactive Mode');
  print('What would you like to do?');
  print('1. Quick setup (15 of each type)');
  print('2. Fleet owners only');
  print('3. Brokers only');
  print('4. Transporters only');
  print('5. Custom amounts');

  stdout.write('\nEnter your choice (1-5): ');
  final choice = stdin.readLineSync() ?? '';

  switch (choice) {
    case '1':
      await TestDataPopulator.quickPopulate();
      break;
    case '2':
      stdout.write('How many fleet owners? (default: 10): ');
      final count = int.tryParse(stdin.readLineSync() ?? '') ?? 10;
      await TestDataPopulator.populateUserType(UserType.fleetOwner, count);
      break;
    case '3':
      stdout.write('How many brokers? (default: 10): ');
      final count = int.tryParse(stdin.readLineSync() ?? '') ?? 10;
      await TestDataPopulator.populateUserType(UserType.broker, count);
      break;
    case '4':
      stdout.write('How many transporters? (default: 10): ');
      final count = int.tryParse(stdin.readLineSync() ?? '') ?? 10;
      await TestDataPopulator.populateUserType(UserType.transporter, count);
      break;
    case '5':
      stdout.write('Fleet owners count (default: 10): ');
      final fleetCount = int.tryParse(stdin.readLineSync() ?? '') ?? 10;

      stdout.write('Brokers count (default: 10): ');
      final brokerCount = int.tryParse(stdin.readLineSync() ?? '') ?? 10;

      stdout.write('Transporters count (default: 10): ');
      final transporterCount = int.tryParse(stdin.readLineSync() ?? '') ?? 10;

      await TestDataPopulator.populateDatabase(
        fleetOwnersCount: fleetCount,
        brokersCount: brokerCount,
        transportersCount: transporterCount,
      );
      break;
    default:
      print('Invalid choice. Using quick setup...');
      await TestDataPopulator.quickPopulate();
  }
}
