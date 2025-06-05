import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:crypto/crypto.dart';

class MSG91Service extends GetxService {
  // MSG91 Configuration
  static const String _baseUrl = 'https://control.msg91.com/api/v5';
  static const String _authKey =
      'YOUR_MSG91_AUTH_KEY'; // Replace with your MSG91 auth key
  static const String _templateId =
      'YOUR_TEMPLATE_ID'; // Replace with your MSG91 template ID

  // For testing purposes, you can use these test credentials
  // Replace with your actual MSG91 credentials in production
  static const bool _isTestMode = true; // Set to false in production

  // Session management
  final Map<String, dynamic> _otpSessions = {};
  final Map<String, int> _otpAttempts = {};
  static const int _maxOtpAttempts = 3;
  static const int _otpValidityMinutes = 5;

  @override
  void onInit() {
    super.onInit();
    debugPrint('MSG91Service initialized');
  }

  /// Generate a random 6-digit OTP
  String _generateOTP() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  /// Create session ID for OTP verification
  String _createSessionId(String phoneNumber) {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final input = phoneNumber + timestamp;
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString().substring(0, 16);
  }

  /// Send OTP via MSG91
  Future<Map<String, dynamic>> sendOTP(String phoneNumber) async {
    try {
      // Clean phone number (remove +91 if present)
      final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
      if (cleanPhone.length != 10) {
        throw Exception('Invalid phone number format');
      }

      final sessionId = _createSessionId(cleanPhone);
      final otp = _generateOTP();

      // In test mode, use a fixed OTP for testing
      final finalOtp = _isTestMode ? '123456' : otp;

      // Store session data
      _otpSessions[sessionId] = {
        'phoneNumber': cleanPhone,
        'otp': finalOtp,
        'timestamp': DateTime.now(),
        'verified': false,
      };

      // Reset attempts for this phone number
      _otpAttempts[cleanPhone] = 0;

      if (_isTestMode) {
        // In test mode, simulate successful OTP send
        debugPrint('Test Mode: OTP $finalOtp sent to $cleanPhone');
        return {
          'success': true,
          'message': 'OTP sent successfully',
          'sessionId': sessionId,
          'requestId': 'test_request_${DateTime.now().millisecondsSinceEpoch}',
          'phoneNumber': cleanPhone,
        };
      }

      // Real MSG91 API call
      final response = await http.post(
        Uri.parse('$_baseUrl/otp'),
        headers: {
          'Content-Type': 'application/json',
          'authkey': _authKey,
        },
        body: jsonEncode({
          'template_id': _templateId,
          'mobile': cleanPhone,
          'authkey': _authKey,
          'otp': finalOtp,
          'otp_length': 6,
          'country_code': '91',
        }),
      );

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['type'] == 'success') {
        return {
          'success': true,
          'message': 'OTP sent successfully',
          'sessionId': sessionId,
          'requestId': responseData['request_id'],
          'phoneNumber': cleanPhone,
        };
      } else {
        throw Exception(responseData['message'] ?? 'Failed to send OTP');
      }
    } catch (e) {
      debugPrint('Error sending OTP: $e');
      throw Exception('Failed to send OTP: ${e.toString()}');
    }
  }

  /// Verify OTP
  Future<Map<String, dynamic>> verifyOTP(String sessionId, String otp) async {
    try {
      final session = _otpSessions[sessionId];
      if (session == null) {
        throw Exception('Invalid session. Please request OTP again.');
      }

      final phoneNumber = session['phoneNumber'];
      final storedOtp = session['otp'];
      final timestamp = session['timestamp'] as DateTime;

      // Check if OTP is expired
      final now = DateTime.now();
      final difference = now.difference(timestamp).inMinutes;
      if (difference > _otpValidityMinutes) {
        _otpSessions.remove(sessionId);
        throw Exception('OTP has expired. Please request a new one.');
      }

      // Check attempts
      final attempts = _otpAttempts[phoneNumber] ?? 0;
      if (attempts >= _maxOtpAttempts) {
        _otpSessions.remove(sessionId);
        _otpAttempts.remove(phoneNumber);
        throw Exception(
            'Maximum OTP attempts exceeded. Please request a new OTP.');
      }

      // Verify OTP
      if (otp == storedOtp) {
        // Mark as verified
        _otpSessions[sessionId]['verified'] = true;
        _otpAttempts.remove(phoneNumber);

        return {
          'success': true,
          'message': 'OTP verified successfully',
          'phoneNumber': phoneNumber,
          'sessionId': sessionId,
        };
      } else {
        // Increment attempts
        _otpAttempts[phoneNumber] = attempts + 1;
        final remainingAttempts = _maxOtpAttempts - _otpAttempts[phoneNumber]!;

        if (remainingAttempts > 0) {
          throw Exception(
              'Invalid OTP. $remainingAttempts attempts remaining.');
        } else {
          _otpSessions.remove(sessionId);
          _otpAttempts.remove(phoneNumber);
          throw Exception('Invalid OTP. Maximum attempts exceeded.');
        }
      }
    } catch (e) {
      debugPrint('Error verifying OTP: $e');
      rethrow;
    }
  }

  /// Resend OTP
  Future<Map<String, dynamic>> resendOTP(String sessionId) async {
    try {
      final session = _otpSessions[sessionId];
      if (session == null) {
        throw Exception('Invalid session. Please start over.');
      }

      final phoneNumber = session['phoneNumber'];

      // Remove old session
      _otpSessions.remove(sessionId);

      // Send new OTP
      return await sendOTP(phoneNumber);
    } catch (e) {
      debugPrint('Error resending OTP: $e');
      throw Exception('Failed to resend OTP: ${e.toString()}');
    }
  }

  /// Check if session is valid and verified
  bool isSessionVerified(String sessionId) {
    final session = _otpSessions[sessionId];
    return session != null && session['verified'] == true;
  }

  /// Get phone number from session
  String? getPhoneFromSession(String sessionId) {
    final session = _otpSessions[sessionId];
    return session?['phoneNumber'];
  }

  /// Clean up expired sessions (call periodically)
  void cleanupExpiredSessions() {
    final now = DateTime.now();
    _otpSessions.removeWhere((sessionId, session) {
      final timestamp = session['timestamp'] as DateTime;
      return now.difference(timestamp).inMinutes > _otpValidityMinutes;
    });
  }

  /// Clear all sessions (for testing)
  void clearAllSessions() {
    _otpSessions.clear();
    _otpAttempts.clear();
  }
}
