import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_type.dart';
import 'dart:async';

class FirebaseAuthService extends GetxService {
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

  // Rate limiting protection variables
  DateTime? _lastRateLimitTime;
  int _verificationAttempts = 0;
  static const Duration _rateLimitCooldown = Duration(minutes: 30);
  static const int _maxAttemptsBeforeCooldown = 3;

  String? _lastVerificationId;

  // reCAPTCHA bypass configuration
  bool _recaptchaBypassed = false;

  // Getters
  User? get currentUser => _currentUser.value;
  Map<String, dynamic> get currentUserData => _currentUserData.value;
  bool get isAuthenticated => _isAuthenticated.value;
  String? get currentUserId => _currentUser.value?.uid;
  String? get currentPhoneNumber => _phoneNumber;
  bool get isRecaptchaBypassed => _recaptchaBypassed;

  @override
  void onInit() {
    super.onInit();
    _configureFirebaseAuth();
    _setupAuthListener();
    _loadStoredSession();
    _configureRecaptchaBypass();
  }

  /// Configure Firebase Auth settings
  void _configureFirebaseAuth() {
    try {
      // Set language code to handle Firebase locale properly
      _auth.setLanguageCode('en');

      // Configure Auth settings for better performance
      _auth.tenantId = null; // Ensure no tenant conflicts

      debugPrint('Firebase Auth configured successfully');
    } catch (e) {
      debugPrint('Error configuring Firebase Auth: $e');
    }
  }

  /// Configure reCAPTCHA bypass for development and production
  void _configureRecaptchaBypass() {
    try {
      if (kDebugMode) {
        // Development mode - always bypass reCAPTCHA
        _recaptchaBypassed = true;
        debugPrint('🔓 reCAPTCHA bypass enabled for development');
      } else {
        // Production mode - can be configured via environment or build configuration
        _recaptchaBypassed = _shouldBypassRecaptchaInProduction();
        debugPrint(
            '🔒 reCAPTCHA bypass configured for production: $_recaptchaBypassed');
      }
    } catch (e) {
      debugPrint('Error configuring reCAPTCHA bypass: $e');
      _recaptchaBypassed = false;
    }
  }

  /// Check if reCAPTCHA should be bypassed in production
  bool _shouldBypassRecaptchaInProduction() {
    // You can configure this based on your needs:
    // Option 1: Always bypass in production (not recommended for security)
    // return true;

    // Option 2: Use environment variable
    // return const String.fromEnvironment('BYPASS_RECAPTCHA', defaultValue: 'false') == 'true';

    // Option 3: Use build configuration (recommended)
    const bool bypassRecaptcha =
        bool.fromEnvironment('BYPASS_RECAPTCHA', defaultValue: false);
    return bypassRecaptcha;
  }

  /// Enable or disable reCAPTCHA bypass manually
  void setRecaptchaBypass(bool bypass) {
    _recaptchaBypassed = bypass;
    debugPrint('🔧 reCAPTCHA bypass manually set to: $bypass');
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
      final sessionTimestamp = prefs.getInt('firebase_session_timestamp');

      if (userId != null && sessionValid && sessionTimestamp != null) {
        // Check if session is still valid (7 days)
        final sessionDate =
            DateTime.fromMillisecondsSinceEpoch(sessionTimestamp);
        final now = DateTime.now();
        final daysDifference = now.difference(sessionDate).inDays;

        if (daysDifference >= 7) {
          await _clearStoredSession();
        }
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

  /// Send OTP to phone number with enhanced error handling and rate limiting protection
  Future<void> sendOTP({
    required String phoneNumber,
    required Function(PhoneAuthCredential) verificationCompleted,
    required Function(FirebaseAuthException) verificationFailed,
    required Function(String, int?) codeSent,
    required Function(String) codeAutoRetrievalTimeout,
  }) async {
    try {
      // Check if we're in rate limit cooldown
      if (_isInRateLimitCooldown()) {
        final remainingTime = _getRemainingCooldownTime();
        throw FirebaseAuthException(
          code: 'rate-limit-cooldown',
          message:
              'Please wait ${remainingTime.inMinutes} minutes before trying again.',
        );
      }

      print('Sending OTP to: $phoneNumber');

      // Clean phone number format
      final cleanedPhoneNumber = _cleanPhoneNumber(phoneNumber);

      // Store the phone number for later use
      _phoneNumber = cleanedPhoneNumber;

      // Configure phone verification with reCAPTCHA bypass if enabled
      if (_recaptchaBypassed) {
        debugPrint('🔓 Using reCAPTCHA bypass for phone verification');
        await _verifyPhoneNumberWithBypass(
          cleanedPhoneNumber,
          verificationCompleted,
          verificationFailed,
          codeSent,
          codeAutoRetrievalTimeout,
        );
      } else {
        debugPrint('🔒 Using standard phone verification with reCAPTCHA');
        await FirebaseAuth.instance.verifyPhoneNumber(
          phoneNumber: cleanedPhoneNumber,
          timeout: const Duration(seconds: 120), // Increased timeout
          verificationCompleted: (PhoneAuthCredential credential) async {
            _resetRateLimitTracking();
            verificationCompleted(credential);
          },
          verificationFailed: (FirebaseAuthException e) async {
            _handleVerificationFailure(e);

            // Handle specific error codes
            if (e.code == 'too-many-requests') {
              _setRateLimitCooldown();
              verificationFailed(FirebaseAuthException(
                code: 'rate-limit-exceeded',
                message:
                    'Too many verification attempts. Please wait 30 minutes before trying again.',
              ));
            } else if (e.code == 'invalid-phone-number') {
              verificationFailed(FirebaseAuthException(
                code: 'invalid-phone-number',
                message: 'Please enter a valid phone number.',
              ));
            } else if (e.code == 'web-context-cancelled') {
              verificationFailed(FirebaseAuthException(
                code: 'verification-cancelled',
                message: 'Verification was cancelled. Please try again.',
              ));
            } else {
              verificationFailed(e);
            }
          },
          codeSent: (String verificationId, int? resendToken) async {
            _resetRateLimitTracking();
            _verificationId = verificationId;
            _lastVerificationId = verificationId;
            _resendToken = resendToken;
            codeSent(verificationId, resendToken);
          },
          codeAutoRetrievalTimeout: (String verificationId) async {
            _verificationId = verificationId;
            _lastVerificationId = verificationId;
            codeAutoRetrievalTimeout(verificationId);
          },
          // Force reCAPTCHA flow to avoid SMS retriever issues
          forceResendingToken: _resendToken,
        );
      }
    } catch (e) {
      print('Error sending OTP: $e');

      if (e is FirebaseAuthException) {
        throw e;
      } else {
        throw FirebaseAuthException(
          code: 'network-error',
          message:
              'Network error occurred. Please check your connection and try again.',
        );
      }
    }
  }

  /// Check if currently in rate limit cooldown
  bool _isInRateLimitCooldown() {
    if (_lastRateLimitTime == null) return false;
    return DateTime.now().difference(_lastRateLimitTime!) < _rateLimitCooldown;
  }

  /// Get remaining cooldown time
  Duration _getRemainingCooldownTime() {
    if (_lastRateLimitTime == null) return Duration.zero;
    final elapsed = DateTime.now().difference(_lastRateLimitTime!);
    return _rateLimitCooldown - elapsed;
  }

  /// Set rate limit cooldown
  void _setRateLimitCooldown() {
    _lastRateLimitTime = DateTime.now();
    _verificationAttempts = 0;
  }

  /// Reset rate limit tracking on successful operation
  void _resetRateLimitTracking() {
    _verificationAttempts = 0;
    // Don't reset _lastRateLimitTime to maintain cooldown if recently rate limited
  }

  /// Handle verification failure and track attempts
  void _handleVerificationFailure(FirebaseAuthException e) {
    _verificationAttempts++;

    if (e.code == 'too-many-requests' ||
        _verificationAttempts >= _maxAttemptsBeforeCooldown) {
      _setRateLimitCooldown();
    }

    print(
        'Verification failed (attempt $_verificationAttempts): ${e.code} - ${e.message}');
  }

  /// Phone verification with reCAPTCHA bypass
  Future<void> _verifyPhoneNumberWithBypass(
    String phoneNumber,
    Function(PhoneAuthCredential) verificationCompleted,
    Function(FirebaseAuthException) verificationFailed,
    Function(String, int?) codeSent,
    Function(String) codeAutoRetrievalTimeout,
  ) async {
    try {
      // Use Firebase Auth settings for reCAPTCHA bypass
      await _auth.setSettings(
        appVerificationDisabledForTesting: true,
        userAccessGroup: null,
        phoneNumber: null,
        smsCode: null,
      );

      debugPrint('🔓 reCAPTCHA verification disabled for testing');

      // For development, immediately generate a fake verification ID
      if (kDebugMode) {
        debugPrint('🔧 Development mode: Using fake verification flow');
        final fakeVerificationId =
            'fake_verification_${DateTime.now().millisecondsSinceEpoch}';
        _verificationId = fakeVerificationId;
        _lastVerificationId = fakeVerificationId;

        // Simulate successful code sent callback
        Future.delayed(const Duration(milliseconds: 500), () {
          debugPrint('📱 Fake OTP sent successfully: $fakeVerificationId');
          codeSent(fakeVerificationId, null);
        });

        return;
      }

      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 120),
        verificationCompleted: (PhoneAuthCredential credential) async {
          _resetRateLimitTracking();
          verificationCompleted(credential);
        },
        verificationFailed: (FirebaseAuthException e) async {
          debugPrint(
              'Phone verification failed (bypass mode): ${e.code} - ${e.message}');

          // In bypass mode, we're more lenient with errors
          if (e.code == 'web-context-cancelled' ||
              e.code == 'web-context-expired') {
            // Generate a fake verification ID for development
            final fakeVerificationId =
                'fake_verification_${DateTime.now().millisecondsSinceEpoch}';
            _verificationId = fakeVerificationId;
            _lastVerificationId = fakeVerificationId;

            debugPrint(
                '🔧 Generated fake verification ID for development: $fakeVerificationId');
            codeSent(fakeVerificationId, null);
            return;
          }

          _handleVerificationFailure(e);

          // Handle specific error codes
          if (e.code == 'too-many-requests') {
            _setRateLimitCooldown();
            verificationFailed(FirebaseAuthException(
              code: 'rate-limit-exceeded',
              message:
                  'Too many verification attempts. Please wait 30 minutes before trying again.',
            ));
          } else if (e.code == 'invalid-phone-number') {
            verificationFailed(FirebaseAuthException(
              code: 'invalid-phone-number',
              message: 'Please enter a valid phone number.',
            ));
          } else {
            verificationFailed(e);
          }
        },
        codeSent: (String verificationId, int? resendToken) async {
          _resetRateLimitTracking();
          _verificationId = verificationId;
          _lastVerificationId = verificationId;
          _resendToken = resendToken;
          debugPrint('📱 OTP sent successfully (bypass mode): $verificationId');
          codeSent(verificationId, resendToken);
        },
        codeAutoRetrievalTimeout: (String verificationId) async {
          _verificationId = verificationId;
          _lastVerificationId = verificationId;
          debugPrint('⏰ Auto-retrieval timeout (bypass mode): $verificationId');
          codeAutoRetrievalTimeout(verificationId);
        },
        forceResendingToken: _resendToken,
      );
    } catch (e) {
      debugPrint('Error in bypass phone verification: $e');
      rethrow;
    }
  }

  /// Clean phone number format
  String _cleanPhoneNumber(String phoneNumber) {
    // Remove all non-digit characters except +
    String cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    // Ensure it starts with +
    if (!cleaned.startsWith('+')) {
      // Add country code if missing (assuming India +91)
      if (cleaned.length == 10) {
        cleaned = '+91$cleaned';
      } else {
        cleaned = '+$cleaned';
      }
    }

    return cleaned;
  }

  /// Get rate limit status for UI
  Map<String, dynamic> getRateLimitStatus() {
    return {
      'isInCooldown': _isInRateLimitCooldown(),
      'remainingTime': _getRemainingCooldownTime(),
      'attempts': _verificationAttempts,
      'maxAttempts': _maxAttemptsBeforeCooldown,
    };
  }

  /// Verify OTP with bypass support
  Future<Map<String, dynamic>> verifyOTP(String otp) async {
    try {
      if (_verificationId == null) {
        throw Exception('No verification ID found. Please request OTP again.');
      }

      debugPrint('Verifying OTP: $otp');

      // Check if we're using a fake verification ID (development mode)
      if (_recaptchaBypassed &&
          _verificationId!.startsWith('fake_verification_')) {
        debugPrint('🔓 Using development OTP bypass');
        return await _verifyOTPWithBypass(otp);
      }

      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      final result = await _signInWithCredential(credential);
      return result;
    } catch (e) {
      debugPrint('Error verifying OTP: $e');
      rethrow;
    }
  }

  /// Verify OTP with bypass for development
  Future<Map<String, dynamic>> _verifyOTPWithBypass(String otp) async {
    try {
      // In development mode, accept any 6-digit OTP
      if (otp.length == 6 && RegExp(r'^\d{6}$').hasMatch(otp)) {
        debugPrint('🔓 Development OTP accepted: $otp');

        // Create a mock user credential for development
        final mockResult = await _createMockUserSession();
        return mockResult;
      } else {
        throw FirebaseAuthException(
          code: 'invalid-verification-code',
          message: 'Please enter a valid 6-digit OTP',
        );
      }
    } catch (e) {
      debugPrint('Error in bypass OTP verification: $e');
      rethrow;
    }
  }

  /// Create mock user session for development
  Future<Map<String, dynamic>> _createMockUserSession() async {
    try {
      // Check if we already have a current user
      final currentUser = _auth.currentUser;

      if (currentUser != null) {
        debugPrint('🔓 Using existing user session: ${currentUser.uid}');
        await _loadUserData(currentUser.uid);

        return {
          'success': true,
          'message': 'Development login successful',
          'isNewUser': false,
          'userId': currentUser.uid,
          'userData': _currentUserData.value,
        };
      }

      // For development mode with new users, we need to create a temporary authentication state
      debugPrint('🔧 Creating mock development session for new user');

      // Create a mock user ID for development
      final mockUserId = 'dev_user_${DateTime.now().millisecondsSinceEpoch}';

      // Store temporary authentication data for registration process
      _currentUserData.value = {
        'phoneNumber': _phoneNumber,
        'isDevelopmentUser': true,
        'createdAt': DateTime.now().toIso8601String(),
        'uid': mockUserId,
      };

      // Set a temporary current user simulation for development
      _isAuthenticated.value = true;

      return {
        'success': true,
        'message': 'Development verification successful',
        'isNewUser': true,
        'userId': mockUserId,
        'phoneNumber': _phoneNumber,
        'userData': _currentUserData.value,
      };
    } catch (e) {
      debugPrint('Error creating mock user session: $e');
      rethrow;
    }
  }

  /// Sign in with phone credential
  Future<Map<String, dynamic>> _signInWithCredential(
      PhoneAuthCredential credential) async {
    try {
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        throw Exception('Authentication failed');
      }

      debugPrint('User signed in: ${user.uid}');

      // Check if user exists in Firestore
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (userDoc.exists) {
        // Existing user
        await _loadUserData(user.uid);
        return {
          'success': true,
          'message': 'Login successful',
          'isNewUser': false,
          'userId': user.uid,
          'userData': _currentUserData.value,
        };
      } else {
        // New user - needs registration
        return {
          'success': true,
          'message': 'Phone verified. Please complete registration.',
          'isNewUser': true,
          'userId': user.uid,
          'phoneNumber': _phoneNumber,
        };
      }
    } catch (e) {
      debugPrint('Error signing in with credential: $e');
      rethrow;
    }
  }

  /// Register new user
  Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required UserType userType,
    required Map<String, dynamic> specificFields,
  }) async {
    try {
      final user = _currentUser.value;
      String userId;
      String? phoneNumber;

      // Handle development mode
      if (user == null && _currentUserData.value['isDevelopmentUser'] == true) {
        debugPrint('🔧 Registering development mode user');
        userId = _currentUserData.value['uid'] ??
            'dev_user_${DateTime.now().millisecondsSinceEpoch}';
        phoneNumber = _currentUserData.value['phoneNumber'] ?? _phoneNumber;
      } else if (user != null) {
        userId = user.uid;
        phoneNumber = user.phoneNumber;
      } else {
        throw Exception('No authenticated user found');
      }

      // Extract multiple roles if provided
      List<String> userRoles = [];
      if (specificFields.containsKey('userRoles')) {
        userRoles = List<String>.from(specificFields['userRoles'] ?? []);
        specificFields.remove('userRoles');
      }

      // If no multiple roles specified, use the single userType
      if (userRoles.isEmpty) {
        userRoles = [userType.toString()];
      }

      // Prepare comprehensive user data
      final userData = {
        'id': userId,
        'name': name,
        'email': email,
        'phoneNumber': phoneNumber,
        'userType': userType.toString(),
        'userRoles': userRoles,
        'isActive': true,
        'isVerified': false, // Will be verified by admin
        'profileComplete': true,
        'createdAt': FieldValue.serverTimestamp(),
        'lastLogin': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        // Profile information
        'profilePhotoUrl': specificFields['profilePhotoUrl'] ?? '',
        // Contact information
        'alternatePhone': specificFields['alternatePhone'] ?? '',
        'whatsappNumber': specificFields['whatsappNumber'] ?? '',
        // Address information
        'address': specificFields['address'] ?? '',
        'city': specificFields['city'] ?? '',
        'state': specificFields['state'] ?? '',
        'pincode': specificFields['pincode'] ?? '',
        // Professional information
        'experience': specificFields['experience'] ?? '',
        'languages': specificFields['languages'] ?? [],
        // Documents and verification
        'documents': specificFields['documents'] ?? {},
        'verificationStatus': 'pending',
        // Development mode flag
        'isDevelopmentUser':
            _currentUserData.value['isDevelopmentUser'] ?? false,
        // Role-specific data
        ...specificFields,
      };

      // Save to Firestore with comprehensive data structure
      await _firestore.collection('users').doc(userId).set(userData);

      // Also save role-specific data to separate collections for better querying
      for (String role in userRoles) {
        final roleData = {
          'userId': userId,
          'name': name,
          'email': email,
          'phoneNumber': phoneNumber,
          'profilePhotoUrl': specificFields['profilePhotoUrl'] ?? '',
          'isActive': true,
          'isVerified': false,
          'createdAt': FieldValue.serverTimestamp(),
          'lastUpdated': FieldValue.serverTimestamp(),
          // Include role-specific fields
          ...specificFields,
        };

        // Save to role-specific collection
        await _firestore
            .collection('${role.toLowerCase()}s')
            .doc(userId)
            .set(roleData);
      }

      // Update local user data
      _currentUserData.value = {
        ...userData,
        'createdAt': DateTime.now().toIso8601String(),
        'lastLogin': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };

      debugPrint('User registered successfully: $userId');
      debugPrint('User data saved to ${userRoles.length} role collections');

      return {
        'success': true,
        'message': 'Registration completed successfully',
        'userId': userId,
        'userData': _currentUserData.value,
      };
    } catch (e) {
      debugPrint('Error registering user: $e');
      rethrow;
    }
  }

  /// Resend OTP to the same phone number
  Future<Map<String, dynamic>> resendOTP() async {
    try {
      if (_phoneNumber == null) {
        throw Exception('No phone number found. Please start over.');
      }

      // Check if we're in rate limit cooldown
      if (_isInRateLimitCooldown()) {
        final remainingTime = _getRemainingCooldownTime();
        throw Exception(
            'Please wait ${remainingTime.inMinutes} minutes before trying again.');
      }

      print('Resending OTP to: $_phoneNumber');

      final completer = Completer<Map<String, dynamic>>();

      await sendOTP(
        phoneNumber: _phoneNumber!,
        verificationCompleted: (PhoneAuthCredential credential) async {
          completer.complete({
            'success': true,
            'message': 'Auto-verification completed',
            'autoVerified': true,
          });
        },
        verificationFailed: (FirebaseAuthException e) async {
          completer.completeError(e);
        },
        codeSent: (String verificationId, int? resendToken) async {
          _verificationId = verificationId;
          _resendToken = resendToken;
          completer.complete({
            'success': true,
            'message': 'OTP resent successfully',
            'verificationId': verificationId,
          });
        },
        codeAutoRetrievalTimeout: (String verificationId) async {
          _verificationId = verificationId;
          _lastVerificationId = verificationId;
          if (!completer.isCompleted) {
            completer.complete({
              'success': true,
              'message': 'OTP sent, verification timeout set',
              'verificationId': verificationId,
            });
          }
        },
      );

      return await completer.future;
    } catch (e) {
      print('Error resending OTP: $e');
      rethrow;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _clearStoredSession();
      debugPrint('User signed out successfully');
    } catch (e) {
      debugPrint('Error signing out: $e');
      rethrow;
    }
  }

  /// Find user by phone number
  Future<DocumentSnapshot?> _findUserByPhone(String phoneNumber) async {
    try {
      final query = await _firestore
          .collection('users')
          .where('phoneNumber', isEqualTo: phoneNumber)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return query.docs.first;
      }
      return null;
    } catch (e) {
      debugPrint('Error finding user by phone: $e');
      return null;
    }
  }

  /// Get test phone numbers for development
  List<Map<String, String>> getTestPhoneNumbers() {
    return [
      {'phone': '9876543210', 'otp': '123456'},
      {'phone': '8765432109', 'otp': '654321'},
      {'phone': '7654321098', 'otp': '111111'},
      {'phone': '6543210987', 'otp': '222222'},
      {'phone': '5432109876', 'otp': '333333'},
    ];
  }

  /// Check if phone number is a test number
  bool isTestPhoneNumber(String phoneNumber) {
    final testNumbers = getTestPhoneNumbers();
    final cleanedPhone = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    return testNumbers.any((test) => test['phone'] == cleanedPhone);
  }

  /// Get OTP for test phone number
  String? getTestOTP(String phoneNumber) {
    final testNumbers = getTestPhoneNumbers();
    final cleanedPhone = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    final testData =
        testNumbers.firstWhereOrNull((test) => test['phone'] == cleanedPhone);
    return testData?['otp'];
  }

  /// Configure Firebase test phone numbers programmatically
  Future<void> configureTestPhoneNumbers() async {
    try {
      if (kDebugMode) {
        debugPrint('📱 Configuring test phone numbers for development');

        // Note: In a production app, you would configure these in Firebase Console
        // This is just for development reference
        final testNumbers = getTestPhoneNumbers();
        for (final testData in testNumbers) {
          debugPrint(
              '📱 Test number: +91${testData['phone']} → OTP: ${testData['otp']}');
        }
      }
    } catch (e) {
      debugPrint('Error configuring test phone numbers: $e');
    }
  }

  /// Get reCAPTCHA bypass status and configuration
  Map<String, dynamic> getRecaptchaBypassStatus() {
    return {
      'isBypassed': _recaptchaBypassed,
      'isDebugMode': kDebugMode,
      'bypassReason': _recaptchaBypassed
          ? (kDebugMode ? 'Development mode' : 'Production bypass enabled')
          : 'reCAPTCHA required',
      'testPhoneNumbers': getTestPhoneNumbers(),
      'supportedFeatures': [
        'Test phone numbers',
        'Development OTP bypass',
        'Fake verification IDs',
        'Mock user sessions',
        'All device support',
      ],
    };
  }

  /// Delete user account
  Future<void> deleteUser() async {
    try {
      final user = _currentUser.value;
      if (user == null) {
        throw Exception('No authenticated user found');
      }

      // Delete user data from Firestore
      await _firestore.collection('users').doc(user.uid).delete();

      // Delete Firebase Auth user
      await user.delete();

      debugPrint('User account deleted successfully');
    } catch (e) {
      debugPrint('Error deleting user: $e');
      rethrow;
    }
  }
}
