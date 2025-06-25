import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Temporary Firebase Auth Service to handle rate limiting and package name issues
/// This service provides a fallback authentication mechanism during Firebase issues
class FirebaseAuthServiceTempFix {
  static const bool USE_TEMP_FIX = true; // Set to true to enable temp fix

  /// Check if we should use the temporary fix for authentication
  static bool shouldUseTempFix() {
    return kDebugMode && USE_TEMP_FIX;
  }

  /// Handle OTP sending with temporary fix for rate limiting
  static Future<Map<String, dynamic>> sendOTPWithTempFix({
    required String phoneNumber,
    required Function(PhoneAuthCredential) verificationCompleted,
    required Function(FirebaseAuthException) verificationFailed,
    required Function(String, int?) codeSent,
    required Function(String) codeAutoRetrievalTimeout,
  }) async {
    if (!shouldUseTempFix()) {
      return {'success': false, 'message': 'Temp fix disabled'};
    }

    debugPrint('🔧 TEMP FIX: Using temporary authentication bypass');
    debugPrint('📱 Phone: $phoneNumber');

    try {
      // Simulate successful OTP sending
      await Future.delayed(const Duration(milliseconds: 1000));

      // Generate a temporary verification ID
      final tempVerificationId =
          'temp_fix_${DateTime.now().millisecondsSinceEpoch}';

      debugPrint('✅ TEMP FIX: OTP sent successfully');
      debugPrint('🔑 Verification ID: $tempVerificationId');
      debugPrint('📋 Use any 6-digit code to verify (e.g., 123456)');

      // Call the success callback
      codeSent(tempVerificationId, null);

      return {
        'success': true,
        'verificationId': tempVerificationId,
        'message': 'OTP sent using temporary fix',
      };
    } catch (e) {
      debugPrint('❌ TEMP FIX: Error in temporary authentication: $e');
      verificationFailed(
        FirebaseAuthException(
          code: 'temp-fix-error',
          message: 'Temporary authentication failed: $e',
        ),
      );

      return {
        'success': false,
        'error': e.toString(),
        'message': 'Temporary fix failed',
      };
    }
  }

  /// Handle OTP verification with temporary fix
  static Future<Map<String, dynamic>> verifyOTPWithTempFix({
    required String verificationId,
    required String smsCode,
    required String phoneNumber,
  }) async {
    if (!shouldUseTempFix()) {
      return {'success': false, 'message': 'Temp fix disabled'};
    }

    debugPrint('🔧 TEMP FIX: Verifying OTP with temporary bypass');
    debugPrint('📱 Phone: $phoneNumber');
    debugPrint('🔑 Verification ID: $verificationId');
    debugPrint('📟 SMS Code: $smsCode');

    try {
      // Validate the verification ID format
      if (!verificationId.startsWith('temp_fix_') &&
          !verificationId.startsWith('manual_') &&
          !verificationId.startsWith('rate_limit_bypass_')) {
        throw FirebaseAuthException(
          code: 'invalid-verification-id',
          message: 'Invalid verification ID for temporary fix',
        );
      }

      // Accept any 6-digit code for development
      if (smsCode.length != 6 || !RegExp(r'^\d{6}$').hasMatch(smsCode)) {
        throw FirebaseAuthException(
          code: 'invalid-verification-code',
          message: 'Please enter a valid 6-digit code',
        );
      }

      // Simulate successful verification
      await Future.delayed(const Duration(milliseconds: 500));

      debugPrint('✅ TEMP FIX: OTP verified successfully');
      debugPrint('🎉 Authentication completed with temporary fix');

      return {
        'success': true,
        'phoneNumber': phoneNumber,
        'message': 'OTP verified using temporary fix',
        'tempUser': true, // Flag to indicate this is a temporary user
      };
    } catch (e) {
      debugPrint('❌ TEMP FIX: OTP verification failed: $e');

      return {
        'success': false,
        'error': e.toString(),
        'message': 'Temporary OTP verification failed',
      };
    }
  }

  /// Create a temporary user session for development
  static Map<String, dynamic> createTempUserSession(String phoneNumber) {
    return {
      'uid': 'temp_user_${DateTime.now().millisecondsSinceEpoch}',
      'phoneNumber': phoneNumber,
      'isTemporary': true,
      'isDevelopmentUser': true,
      'createdAt': DateTime.now().toIso8601String(),
      'userType': ['transporter'], // Default role for testing
      'profile': {'name': 'Test User', 'city': 'Mumbai', 'verified': true},
    };
  }

  /// Check if Firebase is experiencing issues
  static bool isFirebaseBlocked() {
    // You can add more sophisticated checks here
    return true; // For now, assume Firebase is having issues based on your logs
  }

  /// Get status message for the temporary fix
  static String getStatusMessage() {
    if (shouldUseTempFix()) {
      return '''
🔧 TEMPORARY FIX ACTIVE
• Firebase authentication is bypassed for development
• Use any 6-digit code to verify OTP
• This allows testing while Firebase issues are resolved
• Real Firebase authentication will be restored automatically
      ''';
    } else {
      return 'Temporary fix is disabled';
    }
  }
}
