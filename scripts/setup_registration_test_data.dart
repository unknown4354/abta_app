import 'dart:io';

void main() async {
  print('🚀 ABTA Registration Test Data Complete Setup');
  print('=============================================');

  final setupManager = RegistrationTestDataSetup();
  await setupManager.runCompleteSetup();
}

class RegistrationTestDataSetup {
  Future<void> runCompleteSetup() async {
    try {
      print('📋 Step 1: Generating test data files...');
      await _runDataGenerator();

      print('\n📤 Step 2: Uploading to Firestore...');
      await _runFirestoreUploader();

      print('\n✅ Complete setup finished successfully!');
      print(
          '💡 Your Firestore database now contains comprehensive registration test data.');
    } catch (e) {
      print('❌ Error during setup: $e');
      exit(1);
    }
  }

  Future<void> _runDataGenerator() async {
    try {
      final result = await Process.run(
        'dart',
        ['run', 'scripts/create_registration_test_data.dart'],
        workingDirectory: '.',
      );

      if (result.exitCode == 0) {
        print(result.stdout);
        print('✅ Test data generation completed');
      } else {
        print('❌ Error generating test data:');
        print(result.stderr);
        throw Exception('Data generation failed');
      }
    } catch (e) {
      print('❌ Failed to run data generator: $e');
      rethrow;
    }
  }

  Future<void> _runFirestoreUploader() async {
    try {
      final result = await Process.run(
        'dart',
        ['run', 'scripts/upload_registration_data_to_firestore.dart'],
        workingDirectory: '.',
      );

      if (result.exitCode == 0) {
        print(result.stdout);
        print('✅ Firestore upload completed');
      } else {
        print('❌ Error uploading to Firestore:');
        print(result.stderr);
        throw Exception('Firestore upload failed');
      }
    } catch (e) {
      print('❌ Failed to run Firestore uploader: $e');
      rethrow;
    }
  }
}
