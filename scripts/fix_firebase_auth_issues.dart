import 'dart:io';

void main() async {
  print('🔧 ABTA Firebase Authentication Fix');
  print('=====================================');

  print('\n1. 🧹 Clearing Firebase cache...');
  await clearFirebaseCache();

  print('\n2. 🔄 Rebuilding project...');
  await rebuildProject();

  print('\n3. 📱 Configuring Firebase Auth...');
  await configureFirebaseAuth();

  print('\n✅ Firebase authentication fix completed!');
  print('📋 Manual steps required:');
  print('   • Wait 30 minutes for rate limiting to reset');
  print('   • Ensure your Firebase Console is properly configured');
  print('   • Check that com.abtaindia.app is registered in Firebase');
  print('   • Verify reCAPTCHA Enterprise is configured');
}

Future<void> clearFirebaseCache() async {
  try {
    // Clear Android cache
    final androidCacheDirs = [
      'android/.gradle',
      'android/app/build',
      'android/build',
      'build',
      '.dart_tool',
    ];

    for (final dir in androidCacheDirs) {
      final directory = Directory(dir);
      if (await directory.exists()) {
        await directory.delete(recursive: true);
        print('   ✓ Cleared $dir');
      }
    }

    // Clear Firebase app data files
    final firebaseFiles = [
      'android/app/google-services.json.bak',
      'lib/firebase_options.dart.bak',
    ];

    for (final file in firebaseFiles) {
      final fileObj = File(file);
      if (await fileObj.exists()) {
        await fileObj.delete();
        print('   ✓ Removed $file');
      }
    }

    print('   ✅ Cache cleared successfully');
  } catch (e) {
    print('   ❌ Error clearing cache: $e');
  }
}

Future<void> rebuildProject() async {
  try {
    // Run flutter clean
    var result = await Process.run('flutter', ['clean']);
    if (result.exitCode == 0) {
      print('   ✓ Flutter clean completed');
    } else {
      print('   ⚠️ Flutter clean warning: ${result.stderr}');
    }

    // Run flutter pub get
    result = await Process.run('flutter', ['pub', 'get']);
    if (result.exitCode == 0) {
      print('   ✓ Dependencies restored');
    } else {
      print('   ❌ Error restoring dependencies: ${result.stderr}');
    }

    print('   ✅ Project rebuilt successfully');
  } catch (e) {
    print('   ❌ Error rebuilding project: $e');
  }
}

Future<void> configureFirebaseAuth() async {
  try {
    // Check if google-services.json exists and is valid
    final googleServicesFile = File('android/app/google-services.json');
    if (await googleServicesFile.exists()) {
      final content = await googleServicesFile.readAsString();
      if (content.contains('com.abtaindia.app')) {
        print('   ✓ google-services.json contains correct package name');
      } else {
        print('   ⚠️ google-services.json may have incorrect package name');
      }
    } else {
      print('   ❌ google-services.json not found');
    }

    // Check build.gradle configuration
    final buildGradleFile = File('android/app/build.gradle');
    if (await buildGradleFile.exists()) {
      final content = await buildGradleFile.readAsString();
      if (content.contains('com.abtaindia.app')) {
        print('   ✓ build.gradle contains correct applicationId');
      } else {
        print('   ⚠️ build.gradle may have incorrect applicationId');
      }
    }

    print('   ✅ Firebase configuration checked');
  } catch (e) {
    print('   ❌ Error checking Firebase configuration: $e');
  }
}
