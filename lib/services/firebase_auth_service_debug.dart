import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_type.dart';
import '../models/route_entry.dart';

class FirebaseAuthServiceDebug extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Current user session
  final Rx<User?> _currentUser = Rx<User?>(null);
  final Rx<Map<String, dynamic>> _currentUserData =
      Rx<Map<String, dynamic>>({});
  final RxBool _isAuthenticated = false.obs;

  // OTP verification state
  String? _verificationId;
  int? _resendToken;
  String? _phoneNumber;

  // Debug: Relaxed rate limiting
  DateTime? _lastRateLimitTime;
  int _verificationAttempts = 0;
  static const Duration _rateLimitCooldown =
      Duration(seconds: 30); // Shorter cooldown for debug
  static const int _maxAttemptsBeforeCooldown = 10; // More attempts allowed

  String? _lastVerificationId;

  // Debug: Test phone numbers that bypass normal verification
  static const List<String> debugTestNumbers = [
    '+911234567890',
    '+919876543210',
    '+917019853528',
    '+919999999999',
    '+918888888888',
  ];

  // Getters
  User? get currentUser => _currentUser.value;
  Map<String, dynamic> get currentUserData => _currentUserData.value;
  bool get isAuthenticated => _isAuthenticated.value;
  String? get currentUserId => _currentUser.value?.uid;
  String? get currentPhoneNumber => _phoneNumber;

  @override
  void onInit() {
    super.onInit();
    _configureFirebaseAuthDebug();
    _setupAuthListener();
    _loadStoredSession();
  }

  /// Configure Firebase Auth settings for debug mode
  void _configureFirebaseAuthDebug() {
    try {
      // Set language code
      _auth.setLanguageCode('en');

      // Debug configuration with relaxed security
      _auth.setSettings(
        appVerificationDisabledForTesting:
            true, // Disable app verification for testing
        forceRecaptchaFlow: false, // Disable reCAPTCHA for debug
      );

      debugPrint('✅ Firebase Auth configured for DEBUG mode');
    } catch (e) {
      debugPrint('Error configuring Firebase Auth for debug: $e');
    }
  }

  /// Setup Firebase Auth state listener
  void _setupAuthListener() {
    _auth.authStateChanges().listen((User? user) {
      _currentUser.value = user;
      _isAuthenticated.value = user != null;

      if (user != null) {
        _phoneNumber = user.phoneNumber;
        _loadUserData(user.uid);
        _storeSession(user.uid);
      } else {
        _currentUserData.value = {};
        _phoneNumber = null;
        _clearStoredSession();
      }
    });
  }

  /// Load stored authentication session
  Future<void> _loadStoredSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('firebase_user_id');
      final sessionValid = prefs.getBool('firebase_session_valid') ?? false;

      if (userId != null && sessionValid) {
        // In debug mode, sessions don't expire
        debugPrint('Debug: Session loaded for user: $userId');
      }
    } catch (e) {
      debugPrint('Error loading stored session: $e');
    }
  }

  /// Store authentication session
  Future<void> _storeSession(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('firebase_user_id', userId);
      await prefs.setBool('firebase_session_valid', true);
      await prefs.setInt(
          'firebase_session_timestamp', DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      debugPrint('Error storing session: $e');
    }
  }

  /// Clear stored authentication session
  Future<void> _clearStoredSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('firebase_user_id');
      await prefs.remove('firebase_session_valid');
      await prefs.remove('firebase_session_timestamp');
    } catch (e) {
      debugPrint('Error clearing stored session: $e');
    }
  }

  /// Load user data from Firestore
  Future<void> _loadUserData(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        _currentUserData.value = doc.data() as Map<String, dynamic>;
        await _updateLastLogin(userId);
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  /// Update last login timestamp
  Future<void> _updateLastLogin(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'lastLogin': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error updating last login: $e');
    }
  }

  /// Check if phone number is a test number
  bool _isTestPhoneNumber(String phoneNumber) {
    return debugTestNumbers.contains(phoneNumber) ||
        phoneNumber.startsWith('+9170198535') || // Your specific test number
        phoneNumber.startsWith('+917019853528');
  }

  /// Send OTP with debug-friendly settings
  Future<void> sendOTP({
    required String phoneNumber,
    required Function(PhoneAuthCredential) verificationCompleted,
    required Function(FirebaseAuthException) verificationFailed,
    required Function(String, int?) codeSent,
    required Function(String) codeAutoRetrievalTimeout,
  }) async {
    try {
      debugPrint('🔧 DEBUG: Sending OTP to: $phoneNumber');

      // Clean phone number format
      final cleanedPhoneNumber = _cleanPhoneNumber(phoneNumber);
      _phoneNumber = cleanedPhoneNumber;

      // Debug: Skip rate limiting for test numbers
      if (!_isTestPhoneNumber(cleanedPhoneNumber)) {
        if (_isInRateLimitCooldown() && !kDebugMode) {
          final remainingTime = _getRemainingCooldownTime();
          throw FirebaseAuthException(
            code: 'rate-limit-cooldown',
            message:
                'Please wait ${remainingTime.inSeconds} seconds before trying again.',
          );
        }
      }

      // Use Firebase Phone Auth with relaxed settings
      await _auth.verifyPhoneNumber(
        phoneNumber: cleanedPhoneNumber,
        timeout: Duration(seconds: 120), // Longer timeout for debug
        verificationCompleted: (PhoneAuthCredential credential) {
          debugPrint('🔧 DEBUG: Auto-verification completed');
          verificationCompleted(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('🔧 DEBUG: Phone verification failed: ${e.message}');
          _handleVerificationFailure(e);
          verificationFailed(e);
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('🔧 DEBUG: OTP sent successfully');
          _verificationId = verificationId;
          _resendToken = resendToken;
          _lastVerificationId = verificationId;
          codeSent(verificationId, resendToken);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('🔧 DEBUG: Auto-retrieval timeout');
          codeAutoRetrievalTimeout(verificationId);
        },
      );
    } catch (e) {
      debugPrint('🔧 DEBUG: Error sending OTP: $e');
      if (e is FirebaseAuthException) {
        verificationFailed(e);
      } else {
        verificationFailed(FirebaseAuthException(
          code: 'unknown',
          message: e.toString(),
        ));
      }
    }
  }

  /// Verify OTP with debug settings
  Future<Map<String, dynamic>> verifyOTP(String otp) async {
    try {
      debugPrint('🔧 DEBUG: Verifying OTP: $otp');

      if (_verificationId == null) {
        throw FirebaseAuthException(
          code: 'no-verification-id',
          message: 'No verification ID found. Please request OTP first.',
        );
      }

      // Create credential
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      // Sign in with credential
      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user != null) {
        debugPrint('🔧 DEBUG: OTP verified successfully');

        // Check if user is new
        final bool isNewUser =
            userCredential.additionalUserInfo?.isNewUser ?? false;

        return {
          'success': true,
          'user': user,
          'isNewUser': isNewUser,
          'message': 'OTP verified successfully',
        };
      } else {
        throw FirebaseAuthException(
          code: 'user-null',
          message: 'User is null after successful authentication',
        );
      }
    } catch (e) {
      debugPrint('🔧 DEBUG: Error verifying OTP: $e');
      return {
        'success': false,
        'error': e.toString(),
        'message': e is FirebaseAuthException ? e.message : e.toString(),
      };
    }
  }

  /// Clean phone number format
  String _cleanPhoneNumber(String phoneNumber) {
    // Remove all non-digit characters
    String cleaned = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');

    // Add country code if not present
    if (cleaned.length == 10 && !cleaned.startsWith('91')) {
      cleaned = '91$cleaned';
    }

    // Add + if not present
    if (!cleaned.startsWith('+')) {
      cleaned = '+$cleaned';
    }

    return cleaned;
  }

  /// Check if in rate limit cooldown (relaxed for debug)
  bool _isInRateLimitCooldown() {
    if (_lastRateLimitTime == null) return false;

    final now = DateTime.now();
    final difference = now.difference(_lastRateLimitTime!);

    return difference < _rateLimitCooldown &&
        _verificationAttempts >= _maxAttemptsBeforeCooldown;
  }

  /// Get remaining cooldown time
  Duration _getRemainingCooldownTime() {
    if (_lastRateLimitTime == null) return Duration.zero;

    final now = DateTime.now();
    final elapsed = now.difference(_lastRateLimitTime!);
    final remaining = _rateLimitCooldown - elapsed;

    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Get rate limit status
  Map<String, dynamic> getRateLimitStatus() {
    return {
      'isInCooldown': _isInRateLimitCooldown(),
      'remainingTime': _getRemainingCooldownTime(),
      'attempts': _verificationAttempts,
      'maxAttempts': _maxAttemptsBeforeCooldown,
    };
  }

  /// Handle verification failure
  void _handleVerificationFailure(FirebaseAuthException e) {
    _verificationAttempts++;
    _lastRateLimitTime = DateTime.now();

    debugPrint(
        '🔧 DEBUG: Verification failed - Attempts: $_verificationAttempts');
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _clearStoredSession();
      _verificationId = null;
      _phoneNumber = null;
      _verificationAttempts = 0;
      _lastRateLimitTime = null;

      debugPrint('🔧 DEBUG: User signed out successfully');
    } catch (e) {
      debugPrint('🔧 DEBUG: Error signing out: $e');
    }
  }

  /// Get current user profile
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    if (!isAuthenticated || currentUserId == null) {
      return null;
    }

    try {
      final doc =
          await _firestore.collection('users').doc(currentUserId!).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint('🔧 DEBUG: Error getting user profile: $e');
      return null;
    }
  }
}
