import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:async';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../utils/security_utils.dart';

/// Extremely robust OTP authentication service with comprehensive security features
class RobustOTPService extends GetxService {
  static const String _storageKey = 'otp_session_data';
  static const String _attemptsKey = 'otp_attempts';
  static const String _blockedNumbersKey = 'blocked_numbers';
  static const String _deviceIdKey = 'device_id';

  static const int _maxOtpAttempts = 3;
  static const int _maxDailyOtpRequests = 5;
  static const Duration _otpValidityDuration = Duration(minutes: 10);
  static const Duration _resendCooldown = Duration(seconds: 30);
  static const Duration _blockDuration = Duration(hours: 24);
  static const Duration _sessionTimeout = Duration(minutes: 30);

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GetStorage _storage = GetStorage();

  // Reactive variables
  final RxString _currentPhoneNumber = ''.obs;
  final RxString _verificationId = ''.obs;
  final RxInt _resendToken = 0.obs;
  final RxBool _isOtpSent = false.obs;
  final RxBool _isVerifying = false.obs;
  final RxBool _isSendingOtp = false.obs;
  final RxInt _remainingTime = 0.obs;
  final RxInt _remainingAttempts = _maxOtpAttempts.obs;
  final RxBool _isBlocked = false.obs;
  final RxString _deviceId = ''.obs;

  Timer? _countdownTimer;
  Timer? _sessionTimer;
  String? _lastOtpHash;
  DateTime? _lastOtpSentTime;
  String? _sessionToken;

  // Getters
  String get currentPhoneNumber => _currentPhoneNumber.value;
  String get verificationId => _verificationId.value;
  bool get isOtpSent => _isOtpSent.value;
  bool get isVerifying => _isVerifying.value;
  bool get isSendingOtp => _isSendingOtp.value;
  int get remainingTime => _remainingTime.value;
  int get remainingAttempts => _remainingAttempts.value;
  bool get isBlocked => _isBlocked.value;
  bool get canResendOtp => _remainingTime.value == 0 && !_isBlocked.value;

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initializeService();
  }

  @override
  void onClose() {
    _countdownTimer?.cancel();
    _sessionTimer?.cancel();
    super.onClose();
  }

  /// Initialize the service with device fingerprinting and session recovery
  Future<void> _initializeService() async {
    try {
      // Generate or retrieve device ID
      _deviceId.value = _storage.read(_deviceIdKey) ?? _generateDeviceId();
      await _storage.write(_deviceIdKey, _deviceId.value);

      // Check for blocked status
      await _checkBlockedStatus();

      // Recover session if exists
      await _recoverSession();

      // Setup automatic cleanup
      _setupPeriodicCleanup();
    } catch (e) {
      debugPrint('Error initializing OTP service: $e');
    }
  }

  /// Generate a unique device ID for device fingerprinting
  String _generateDeviceId() {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();
    return String.fromCharCodes(Iterable.generate(
        32, (_) => chars.codeUnitAt(random.nextInt(chars.length))));
  }

  /// Check if the current device/number is blocked
  Future<void> _checkBlockedStatus() async {
    final blockedData =
        _storage.read(_blockedNumbersKey) as Map<String, dynamic>?;
    if (blockedData != null) {
      final blockTime = DateTime.parse(blockedData['blockTime']);
      if (DateTime.now().difference(blockTime) < _blockDuration) {
        _isBlocked.value = true;
        return;
      } else {
        // Unblock if duration has passed
        await _storage.remove(_blockedNumbersKey);
        _isBlocked.value = false;
      }
    }
  }

  /// Recover active session from storage
  Future<void> _recoverSession() async {
    final sessionData = _storage.read(_storageKey) as Map<String, dynamic>?;
    if (sessionData != null) {
      final sessionTime = DateTime.parse(sessionData['timestamp']);
      if (DateTime.now().difference(sessionTime) < _sessionTimeout) {
        _currentPhoneNumber.value = sessionData['phoneNumber'] ?? '';
        _verificationId.value = sessionData['verificationId'] ?? '';
        _isOtpSent.value = sessionData['isOtpSent'] ?? false;
        _sessionToken = sessionData['sessionToken'];

        if (_isOtpSent.value) {
          _startCountdown(sessionData['remainingTime'] ?? 0);
        }
      } else {
        // Clear expired session
        await _clearSession();
      }
    }
  }

  /// Setup periodic cleanup of expired data
  void _setupPeriodicCleanup() {
    Timer.periodic(const Duration(hours: 1), (timer) {
      _cleanupExpiredData();
    });
  }

  /// Clean up expired data
  Future<void> _cleanupExpiredData() async {
    final attemptData = _storage.read(_attemptsKey) as Map<String, dynamic>?;
    if (attemptData != null) {
      final lastAttempt = DateTime.parse(attemptData['lastAttempt']);
      if (DateTime.now().difference(lastAttempt) > const Duration(days: 1)) {
        await _storage.remove(_attemptsKey);
      }
    }
  }

  /// Validate phone number format and security
  bool _validatePhoneNumber(String phoneNumber) {
    // Remove all non-digit characters
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');

    // Check length and format
    if (cleanNumber.length != 10) return false;

    // Check if starts with valid digits (6-9 for Indian mobile numbers)
    final firstDigit = int.tryParse(cleanNumber[0]);
    if (firstDigit == null || firstDigit < 6) return false;

    // Check for sequential or repeated patterns
    if (_hasInvalidPattern(cleanNumber)) return false;

    return true;
  }

  /// Check for invalid patterns in phone number
  bool _hasInvalidPattern(String number) {
    // Check for all same digits
    if (number.split('').toSet().length == 1) return true;

    // Check for sequential patterns
    for (int i = 0; i < number.length - 3; i++) {
      final substring = number.substring(i, i + 4);
      if (_isSequential(substring)) return true;
    }

    return false;
  }

  /// Check if a substring is sequential
  bool _isSequential(String str) {
    for (int i = 0; i < str.length - 1; i++) {
      final current = int.parse(str[i]);
      final next = int.parse(str[i + 1]);
      if (next != current + 1 && next != current - 1) return false;
    }
    return true;
  }

  /// Check daily request limits
  Future<bool> _checkDailyLimits(String phoneNumber) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final key = '${_attemptsKey}_${phoneNumber}_$today';
    final requests = _storage.read(key) ?? 0;

    return requests < _maxDailyOtpRequests;
  }

  /// Increment daily request count
  Future<void> _incrementDailyRequests(String phoneNumber) async {
    final today = DateTime.now().toIso8601String().split('T')[0];
    final key = '${_attemptsKey}_${phoneNumber}_$today';
    final current = _storage.read(key) ?? 0;
    await _storage.write(key, current + 1);
  }

  /// Send OTP with comprehensive validation and security
  Future<OTPResult> sendOTP(String phoneNumber) async {
    try {
      // Prevent multiple simultaneous requests
      if (_isSendingOtp.value) {
        return OTPResult.failure('OTP request already in progress');
      }

      _isSendingOtp.value = true;

      // Validate phone number
      if (!_validatePhoneNumber(phoneNumber)) {
        return OTPResult.failure('Invalid phone number format');
      }

      // Check if blocked
      if (_isBlocked.value) {
        return OTPResult.failure(
            'Number is temporarily blocked. Try again later.');
      }

      // Check daily limits
      if (!await _checkDailyLimits(phoneNumber)) {
        await _blockNumber();
        return OTPResult.failure(
            'Daily OTP limit exceeded. Try again tomorrow.');
      }

      // Check resend cooldown
      if (_lastOtpSentTime != null &&
          DateTime.now().difference(_lastOtpSentTime!) < _resendCooldown) {
        final remaining = _resendCooldown.inSeconds -
            DateTime.now().difference(_lastOtpSentTime!).inSeconds;
        return OTPResult.failure(
            'Please wait $remaining seconds before requesting again');
      }

      // Format phone number
      final formattedNumber =
          '+91${phoneNumber.replaceAll(RegExp(r'[^\d]'), '')}';

      // Generate session token
      _sessionToken = _generateSessionToken();

      final completer = Completer<OTPResult>();

      // Configure Firebase Phone Auth
      await _auth.verifyPhoneNumber(
        phoneNumber: formattedNumber,
        timeout: _otpValidityDuration,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification (rare on real devices)
          try {
            await _auth.signInWithCredential(credential);
            await _onVerificationSuccess();
            completer.complete(OTPResult.success('OTP verified automatically'));
          } catch (e) {
            completer
                .complete(OTPResult.failure('Auto-verification failed: $e'));
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          String message = _getErrorMessage(e);
          if (e.code == 'too-many-requests') {
            _blockNumber();
          }
          completer.complete(OTPResult.failure(message));
        },
        codeSent: (String verificationId, int? resendToken) async {
          _verificationId.value = verificationId;
          _resendToken.value = resendToken ?? 0;
          _currentPhoneNumber.value = phoneNumber;
          _isOtpSent.value = true;
          _lastOtpSentTime = DateTime.now();
          _remainingAttempts.value = _maxOtpAttempts;

          // Save session
          await _saveSession();

          // Increment request count
          await _incrementDailyRequests(phoneNumber);

          // Start countdown
          _startCountdown(_otpValidityDuration.inSeconds);

          // Log security event
          await _logSecurityEvent('otp_sent', {
            'phoneNumber': phoneNumber,
            'deviceId': _deviceId.value,
          });

          completer.complete(OTPResult.success('OTP sent successfully'));
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId.value = verificationId;
        },
      );

      final result = await completer.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () =>
            OTPResult.failure('Request timeout. Please try again.'),
      );

      return result;
    } catch (e) {
      debugPrint('Error sending OTP: $e');
      return OTPResult.failure('Failed to send OTP. Please try again.');
    } finally {
      _isSendingOtp.value = false;
    }
  }

  /// Verify OTP with comprehensive validation
  Future<OTPResult> verifyOTP(String otp) async {
    try {
      if (_isVerifying.value) {
        return OTPResult.failure('Verification already in progress');
      }

      _isVerifying.value = true;

      // Validate OTP format
      if (!_validateOTPFormat(otp)) {
        return OTPResult.failure('Invalid OTP format');
      }

      // Check if verification ID exists
      if (_verificationId.value.isEmpty) {
        return OTPResult.failure(
            'No verification session found. Please request OTP again.');
      }

      // Check remaining attempts
      if (_remainingAttempts.value <= 0) {
        await _blockNumber();
        return OTPResult.failure('Maximum attempts exceeded. Try again later.');
      }

      // Check session validity
      if (!_isSessionValid()) {
        await _clearSession();
        return OTPResult.failure('Session expired. Please request OTP again.');
      }

      // Create credential
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId.value,
        smsCode: otp,
      );

      // Verify with Firebase
      final userCredential = await _auth.signInWithCredential(credential);

      if (userCredential.user != null) {
        await _onVerificationSuccess();

        // Log security event
        await _logSecurityEvent('otp_verified', {
          'phoneNumber': _currentPhoneNumber.value,
          'deviceId': _deviceId.value,
        });

        return OTPResult.success('OTP verified successfully');
      } else {
        return OTPResult.failure('Verification failed. Please try again.');
      }
    } on FirebaseAuthException catch (e) {
      _remainingAttempts.value--;
      await _saveSession();

      String message = _getErrorMessage(e);

      if (_remainingAttempts.value <= 0) {
        await _blockNumber();
        message = 'Maximum attempts exceeded. Number blocked for 24 hours.';
      }

      // Log security event
      await _logSecurityEvent('otp_failed', {
        'phoneNumber': _currentPhoneNumber.value,
        'deviceId': _deviceId.value,
        'error': e.code,
        'attemptsLeft': _remainingAttempts.value,
      });

      return OTPResult.failure(message);
    } catch (e) {
      debugPrint('Error verifying OTP: $e');
      return OTPResult.failure('Verification failed. Please try again.');
    } finally {
      _isVerifying.value = false;
    }
  }

  /// Validate OTP format
  bool _validateOTPFormat(String otp) {
    // Remove any non-digit characters
    final cleanOtp = otp.replaceAll(RegExp(r'[^\d]'), '');

    // Check length
    if (cleanOtp.length != 6) return false;

    // Check for invalid patterns
    if (cleanOtp.split('').toSet().length == 1) return false; // All same digits

    return true;
  }

  /// Check if current session is valid
  bool _isSessionValid() {
    final sessionData = _storage.read(_storageKey) as Map<String, dynamic>?;
    if (sessionData == null) return false;

    final sessionTime = DateTime.parse(sessionData['timestamp']);
    return DateTime.now().difference(sessionTime) < _sessionTimeout;
  }

  /// Handle successful verification
  Future<void> _onVerificationSuccess() async {
    // Clear session
    await _clearSession();

    // Reset attempts
    _remainingAttempts.value = _maxOtpAttempts;

    // Update user document in Firestore
    final user = _auth.currentUser;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).set({
        'phoneNumber': user.phoneNumber,
        'lastLogin': FieldValue.serverTimestamp(),
        'deviceId': _deviceId.value,
        'verifiedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  /// Block number temporarily
  Future<void> _blockNumber() async {
    _isBlocked.value = true;
    await _storage.write(_blockedNumbersKey, {
      'phoneNumber': _currentPhoneNumber.value,
      'deviceId': _deviceId.value,
      'blockTime': DateTime.now().toIso8601String(),
    });

    // Log security event
    await _logSecurityEvent('number_blocked', {
      'phoneNumber': _currentPhoneNumber.value,
      'deviceId': _deviceId.value,
    });
  }

  /// Start countdown timer
  void _startCountdown(int seconds) {
    _remainingTime.value = seconds;
    _countdownTimer?.cancel();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime.value > 0) {
        _remainingTime.value--;
      } else {
        timer.cancel();
      }
    });
  }

  /// Save current session
  Future<void> _saveSession() async {
    await _storage.write(_storageKey, {
      'phoneNumber': _currentPhoneNumber.value,
      'verificationId': _verificationId.value,
      'isOtpSent': _isOtpSent.value,
      'remainingTime': _remainingTime.value,
      'remainingAttempts': _remainingAttempts.value,
      'sessionToken': _sessionToken,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  /// Clear session data
  Future<void> _clearSession() async {
    await _storage.remove(_storageKey);
    _countdownTimer?.cancel();
    _sessionTimer?.cancel();

    _currentPhoneNumber.value = '';
    _verificationId.value = '';
    _isOtpSent.value = false;
    _remainingTime.value = 0;
    _sessionToken = null;
  }

  /// Generate secure session token
  String _generateSessionToken() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final randomBytes = List.generate(32, (_) => Random.secure().nextInt(256));
    final combined =
        '$timestamp${_deviceId.value}${String.fromCharCodes(randomBytes)}';
    return sha256.convert(utf8.encode(combined)).toString();
  }

  /// Log security events
  Future<void> _logSecurityEvent(
      String event, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('security_logs').add({
        'event': event,
        'data': data,
        'timestamp': FieldValue.serverTimestamp(),
        'sessionToken': _sessionToken,
      });
    } catch (e) {
      debugPrint('Error logging security event: $e');
    }
  }

  /// Get user-friendly error message
  String _getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-verification-code':
        return 'Invalid OTP. Please check and try again.';
      case 'invalid-verification-id':
        return 'Verification session expired. Please request new OTP.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'quota-exceeded':
        return 'Service temporarily unavailable. Please try again later.';
      case 'invalid-phone-number':
        return 'Invalid phone number format.';
      case 'missing-phone-number':
        return 'Phone number is required.';
      case 'session-expired':
        return 'Verification session expired. Please request new OTP.';
      default:
        return 'Verification failed. Please try again.';
    }
  }

  /// Resend OTP
  Future<OTPResult> resendOTP() async {
    if (!canResendOtp) {
      return OTPResult.failure('Please wait before requesting again');
    }

    return await sendOTP(_currentPhoneNumber.value);
  }

  /// Cancel current OTP session
  Future<void> cancelOTPSession() async {
    await _clearSession();
  }

  /// Get remaining time formatted
  String get remainingTimeFormatted {
    final minutes = _remainingTime.value ~/ 60;
    final seconds = _remainingTime.value % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

/// Result class for OTP operations
class OTPResult {
  final bool isSuccess;
  final String message;
  final Map<String, dynamic>? data;

  OTPResult._(this.isSuccess, this.message, [this.data]);

  factory OTPResult.success(String message, [Map<String, dynamic>? data]) {
    return OTPResult._(true, message, data);
  }

  factory OTPResult.failure(String message, [Map<String, dynamic>? data]) {
    return OTPResult._(false, message, data);
  }
}
