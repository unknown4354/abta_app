import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// Security utilities for the ABTA app
class SecurityUtils {
  static const String _securitySalt = 'abta_security_2024';

  /// Generate a secure random string
  static String generateSecureRandomString(int length) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();
    return String.fromCharCodes(Iterable.generate(
        length, (_) => chars.codeUnitAt(random.nextInt(chars.length))));
  }

  /// Hash a string with salt
  static String hashWithSalt(String input) {
    final saltedInput = '$input$_securitySalt';
    final bytes = utf8.encode(saltedInput);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Validate phone number format
  static bool isValidPhoneNumber(String phoneNumber) {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');

    // Must be exactly 10 digits
    if (cleanNumber.length != 10) return false;

    // Must start with 6, 7, 8, or 9 for Indian mobile numbers
    final firstDigit = int.tryParse(cleanNumber[0]);
    if (firstDigit == null || firstDigit < 6) return false;

    // Check for suspicious patterns
    if (_hasSuspiciousPattern(cleanNumber)) return false;

    return true;
  }

  /// Check for suspicious patterns in phone numbers
  static bool _hasSuspiciousPattern(String number) {
    // All same digits
    if (number.split('').toSet().length == 1) return true;

    // Sequential ascending (1234567890)
    bool isAscending = true;
    for (int i = 0; i < number.length - 1; i++) {
      if (int.parse(number[i + 1]) != int.parse(number[i]) + 1) {
        isAscending = false;
        break;
      }
    }
    if (isAscending) return true;

    // Sequential descending (9876543210)
    bool isDescending = true;
    for (int i = 0; i < number.length - 1; i++) {
      if (int.parse(number[i + 1]) != int.parse(number[i]) - 1) {
        isDescending = false;
        break;
      }
    }
    if (isDescending) return true;

    // Repeating patterns (1212121212, 1234123412)
    if (_hasRepeatingPattern(number)) return true;

    return false;
  }

  /// Check for repeating patterns
  static bool _hasRepeatingPattern(String number) {
    // Check for 2-digit patterns
    for (int patternLength = 2; patternLength <= 4; patternLength++) {
      if (number.length % patternLength == 0) {
        final pattern = number.substring(0, patternLength);
        bool isRepeating = true;

        for (int i = patternLength; i < number.length; i += patternLength) {
          if (number.substring(i, i + patternLength) != pattern) {
            isRepeating = false;
            break;
          }
        }

        if (isRepeating) return true;
      }
    }

    return false;
  }

  /// Validate OTP format
  static bool isValidOTP(String otp) {
    final cleanOtp = otp.replaceAll(RegExp(r'[^\d]'), '');

    // Must be exactly 6 digits
    if (cleanOtp.length != 6) return false;

    // Cannot be all same digits
    if (cleanOtp.split('').toSet().length == 1) return false;

    // Cannot be sequential
    if (_isSequentialOTP(cleanOtp)) return false;

    return true;
  }

  /// Check if OTP is sequential
  static bool _isSequentialOTP(String otp) {
    // Check ascending sequence
    bool isAscending = true;
    for (int i = 0; i < otp.length - 1; i++) {
      if (int.parse(otp[i + 1]) != (int.parse(otp[i]) + 1) % 10) {
        isAscending = false;
        break;
      }
    }

    // Check descending sequence
    bool isDescending = true;
    for (int i = 0; i < otp.length - 1; i++) {
      if (int.parse(otp[i + 1]) != (int.parse(otp[i]) - 1 + 10) % 10) {
        isDescending = false;
        break;
      }
    }

    return isAscending || isDescending;
  }

  /// Generate a device fingerprint
  static String generateDeviceFingerprint() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = generateSecureRandomString(16);
    final platform = defaultTargetPlatform.toString();

    final fingerprint = '$timestamp-$random-$platform';
    return hashWithSalt(fingerprint);
  }

  /// Create a secure session token
  static String createSessionToken(String phoneNumber, String deviceId) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = generateSecureRandomString(24);
    final data = '$phoneNumber-$deviceId-$timestamp-$random';
    return hashWithSalt(data);
  }

  /// Validate session token format
  static bool isValidSessionToken(String token) {
    // Basic validation - token should be a valid SHA256 hash
    final hexPattern = RegExp(r'^[a-f0-9]{64}$');
    return hexPattern.hasMatch(token);
  }

  /// Rate limiting helper
  static bool isRateLimited(
      List<DateTime> requests, int maxRequests, Duration timeWindow) {
    final now = DateTime.now();
    final cutoff = now.subtract(timeWindow);

    // Remove old requests
    requests.removeWhere((request) => request.isBefore(cutoff));

    return requests.length >= maxRequests;
  }

  /// Clean phone number
  static String cleanPhoneNumber(String phoneNumber) {
    return phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
  }

  /// Format phone number for display
  static String formatPhoneNumber(String phoneNumber) {
    final clean = cleanPhoneNumber(phoneNumber);
    if (clean.length == 10) {
      return '+91 ${clean.substring(0, 5)} ${clean.substring(5)}';
    }
    return phoneNumber;
  }

  /// Check if string contains only digits
  static bool isNumeric(String str) {
    return RegExp(r'^[0-9]+$').hasMatch(str);
  }

  /// Generate a time-based verification code for additional security
  static String generateTimeBasedCode(String phoneNumber, int timeSlot) {
    final data = '$phoneNumber-$timeSlot-$_securitySalt';
    final hash = sha256.convert(utf8.encode(data)).toString();
    // Take first 6 characters and convert to numbers
    final code =
        hash.substring(0, 6).codeUnits.map((e) => (e % 10).toString()).join();
    return code;
  }

  /// Validate time-based code
  static bool validateTimeBasedCode(String phoneNumber, String code,
      {int tolerance = 1}) {
    final currentTimeSlot =
        DateTime.now().millisecondsSinceEpoch ~/ 30000; // 30-second slots

    for (int i = -tolerance; i <= tolerance; i++) {
      final timeSlot = currentTimeSlot + i;
      final expectedCode = generateTimeBasedCode(phoneNumber, timeSlot);
      if (expectedCode == code) return true;
    }

    return false;
  }

  /// Masks sensitive ID numbers showing only last 4 digits
  /// Returns masked string with 'X' characters for privacy
  /// Does NOT mask phone numbers - only ID/document numbers
    static String maskIdNumber(String? value) {
    if (value == null || value.isEmpty || value.trim().isEmpty) return 'N/A';
    
    final cleanValue = value.toString().trim();
    if (cleanValue.length <= 4) {
      return cleanValue; // Don't mask if too short
    }

    // Get last 4 digits
    final last4 = cleanValue.substring(cleanValue.length - 4);

    // Create mask with X characters
    final maskLength = cleanValue.length - 4;
    final mask = 'X' * maskLength;

    return '$mask$last4';
  }

  /// Formats masked ID with appropriate spacing for readability
  /// For Aadhaar-like numbers (12 digits): XXXX-XXXX-1234
  /// For other IDs: Standard masking
  static String maskIdNumberFormatted(String? value) {
    if (value == null || value.isEmpty) return 'N/A';

    final cleanValue = value.toString().replaceAll(RegExp(r'[^0-9A-Za-z]'), '');

    if (cleanValue.length <= 4) {
      return cleanValue; // Don't mask if too short
    }

    // Special formatting for Aadhaar numbers (12 digits)
    if (cleanValue.length == 12 && RegExp(r'^\d+$').hasMatch(cleanValue)) {
      final last4 = cleanValue.substring(8);
      return 'XXXX-XXXX-$last4';
    }

    // Standard masking for other IDs
    return maskIdNumber(cleanValue);
  }

  /// Checks if a field should be masked based on field name/type
  /// Returns true for ID fields, false for phone numbers and other contact info
  static bool shouldMaskField(String fieldName) {
    final lowerFieldName = fieldName.toLowerCase();

    // ID fields that should be masked
    final maskableFields = [
      'aadhaar',
      'pan',
      'gst',
      'license',
      'registration',
      'permit',
      'certificate',
      'document',
      'id',
    ];

    // Fields that should NOT be masked
    final unmaskableFields = [
      'phone',
      'mobile',
      'email',
      'name',
      'address',
      'location',
    ];

    // Check if field should NOT be masked
    for (final field in unmaskableFields) {
      if (lowerFieldName.contains(field)) {
        return false;
      }
    }

    // Check if field should be masked
    for (final field in maskableFields) {
      if (lowerFieldName.contains(field)) {
        return true;
      }
    }

    return false; // Default to not masking
  }
}
