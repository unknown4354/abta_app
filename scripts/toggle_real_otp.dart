#!/usr/bin/env dart

/// Helper script to toggle between real OTP and fake OTP in debug mode
/// Usage:
///   dart scripts/toggle_real_otp.dart --enable    # Enable real OTP
///   dart scripts/toggle_real_otp.dart --disable   # Enable fake OTP (default)
///   dart scripts/toggle_real_otp.dart --status    # Check current status

import 'dart:io';

const String authServiceFile = 'lib/services/firebase_auth_service.dart';
const String realOtpFlag = 'static const bool USE_REAL_OTP_IN_DEBUG = true;';
const String fakeOtpFlag = 'static const bool USE_REAL_OTP_IN_DEBUG = false;';

void main(List<String> args) async {
  if (args.isEmpty || args.contains('--help')) {
    printUsage();
    return;
  }

  final command = args[0];

  switch (command) {
    case '--enable':
      await enableRealOtp();
      break;
    case '--disable':
      await enableFakeOtp();
      break;
    case '--status':
      await checkStatus();
      break;
    default:
      print('❌ Unknown command: $command');
      printUsage();
  }
}

void printUsage() {
  print('🔧 OTP Mode Toggle Script');
  print('Usage:');
  print('  dart scripts/toggle_real_otp.dart --enable    # Enable real OTP');
  print('  dart scripts/toggle_real_otp.dart --disable   # Enable fake OTP');
  print(
      '  dart scripts/toggle_real_otp.dart --status    # Check current status');
  print('  dart scripts/toggle_real_otp.dart --help      # Show this help');
}

Future<void> enableRealOtp() async {
  try {
    await updateOtpFlag(true);
    print('✅ Real OTP enabled in debug mode');
    print('📱 You will now receive actual SMS OTP for testing');
    print('🔄 Run "flutter run" to apply changes');
  } catch (e) {
    print('❌ Error enabling real OTP: $e');
  }
}

Future<void> enableFakeOtp() async {
  try {
    await updateOtpFlag(false);
    print('✅ Fake OTP enabled in debug mode');
    print('🔓 You can now use any 6-digit OTP for testing');
    print('🔄 Run "flutter run" to apply changes');
  } catch (e) {
    print('❌ Error enabling fake OTP: $e');
  }
}

Future<void> checkStatus() async {
  try {
    final file = File(authServiceFile);
    if (!file.existsSync()) {
      print('❌ Auth service file not found: $authServiceFile');
      return;
    }

    final content = await file.readAsString();
    final isRealOtpEnabled = content.contains(realOtpFlag);

    print('🔍 Current OTP Configuration:');
    if (isRealOtpEnabled) {
      print('🔒 Real OTP: ENABLED');
      print('📱 Actual SMS OTP will be sent');
    } else {
      print('🔓 Fake OTP: ENABLED');
      print('🚀 Any 6-digit OTP will work');
    }
  } catch (e) {
    print('❌ Error checking status: $e');
  }
}

Future<void> updateOtpFlag(bool enableRealOtp) async {
  final file = File(authServiceFile);

  if (!file.existsSync()) {
    throw Exception('Auth service file not found: $authServiceFile');
  }

  String content = await file.readAsString();

  // Replace the flag
  if (enableRealOtp) {
    content = content.replaceAll(fakeOtpFlag, realOtpFlag);
  } else {
    content = content.replaceAll(realOtpFlag, fakeOtpFlag);
  }

  await file.writeAsString(content);
}
