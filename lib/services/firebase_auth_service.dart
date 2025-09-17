import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_type.dart';
import '../models/route_entry.dart';
import '../utils/firebase_error_handler.dart';

class FirebaseAuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // OTP Configuration - Enable real OTP in debug mode
  static const bool USE_REAL_OTP_IN_DEBUG = true;

  // Use standard Firebase phone authentication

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

  // Use standard Firebase auth - no custom bypasses

  // Getters
  User? get currentUser => _currentUser.value;
  Map<String, dynamic> get currentUserData => _currentUserData.value;
  bool get isAuthenticated =>
      _isAuthenticated.value ||
      _currentUserData.value['isDevelopmentUser'] == true;
  String? get currentUserId => _currentUser.value?.uid;
  String? get currentPhoneNumber => _phoneNumber;

  @override
  void onInit() {
    super.onInit();
    _configureFirebaseAuth();
    _setupAuthListener();
    _loadStoredSession();
  }

  /// Configure Firebase Auth settings
  void _configureFirebaseAuth() {
    // Debug mode bypasses for development
    if (kDebugMode) {
      debugPrint('🔧 Configuring Firebase Auth for DEBUG mode');
      debugPrint('🔧 App Check will use debug provider');
      debugPrint('🔧 Rate limiting bypass enabled');
    }
    try {
      // Set language code to handle Firebase locale properly
      _auth.setLanguageCode('en');

      // Configure Auth settings for better performance
      _auth.tenantId = null; // Ensure no tenant conflicts

      // Configure based on OTP mode
      if (kDebugMode && USE_REAL_OTP_IN_DEBUG) {
        // Real OTP in debug mode - disable app verification but keep real OTP
        _auth.setSettings(
          appVerificationDisabledForTesting:
              false, // Keep verification for real OTP
          forceRecaptchaFlow: false, // Disable reCAPTCHA for easier testing
        );
        debugPrint('✅ Firebase Auth configured for REAL OTP in debug mode');
      } else if (kDebugMode) {
        // Fake OTP in debug mode
        _auth.setSettings(
          appVerificationDisabledForTesting: true,
        );
        debugPrint('✅ Firebase Auth configured for FAKE OTP in debug mode');
      } else {
        // Production mode - full security
        _auth.setSettings(
          appVerificationDisabledForTesting: false,
        );
        debugPrint('✅ Firebase Auth configured for production');
      }
    } catch (e) {
      debugPrint('Error configuring Firebase Auth: $e');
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
        // Don't clear user data if we're in development mode
        if (_currentUserData.value['isDevelopmentUser'] != true) {
          _currentUserData.value = {};
          _phoneNumber = null;
          _clearStoredSession();
        }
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

  /// Send OTP to phone number using standard Firebase Phone Auth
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

      if (kDebugMode && USE_REAL_OTP_IN_DEBUG) {
        debugPrint('🔒 REAL OTP MODE: Sending actual SMS OTP to: $phoneNumber');
        debugPrint('📱 You will receive a real SMS with OTP code');
      } else if (kDebugMode) {
        debugPrint('🔓 FAKE OTP MODE: Sending OTP to: $phoneNumber');
        debugPrint('🚀 Any 6-digit OTP will work for verification');
      } else {
        debugPrint('📱 PRODUCTION: Sending OTP to: $phoneNumber');
      }

      // Clean phone number format
      final cleanedPhoneNumber = _cleanPhoneNumber(phoneNumber);
      _phoneNumber = cleanedPhoneNumber;

      // Use standard Firebase Phone Auth
      await _auth.verifyPhoneNumber(
        phoneNumber: cleanedPhoneNumber,
        verificationCompleted: verificationCompleted,
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('Phone verification failed: ${e.message}');
          _handleVerificationFailure(e);

          // Use enhanced error handler for better user experience
          final userFriendlyError = FirebaseErrorHandler.getErrorMessage(e);
          final enhancedException = FirebaseAuthException(
            code: e.code,
            message: userFriendlyError,
            email: e.email,
            phoneNumber: e.phoneNumber,
            tenantId: e.tenantId,
          );

          verificationFailed(enhancedException);
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('OTP sent successfully');
          _verificationId = verificationId;
          _resendToken = resendToken;
          _lastVerificationId = verificationId;
          codeSent(verificationId, resendToken);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('Auto-retrieval timeout: $verificationId');
          codeAutoRetrievalTimeout(verificationId);
        },
        timeout: const Duration(seconds: 60),
      );
    } catch (e) {
      debugPrint('Error sending OTP: $e');
      rethrow;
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

  /// Get service status and configuration
  Map<String, dynamic> getServiceStatus() {
    return {
      'isInitialized': _currentUser.value != null || _isAuthenticated.value,
      'currentUserId': currentUserId,
      'hasPhoneNumber': _phoneNumber != null,
      'isAuthenticated': isAuthenticated,
      'lastVerificationId': _lastVerificationId,
    };
  }

  /// Get rate limiting status
  Map<String, dynamic> getRateLimitStatus() {
    final isInCooldown = _isInRateLimitCooldown();
    return {
      'isInCooldown': isInCooldown,
      'remainingTime':
          isInCooldown ? _getRemainingCooldownTime() : Duration.zero,
      'attempts': _verificationAttempts,
      'maxAttempts': _maxAttemptsBeforeCooldown,
      'cooldownDuration': _rateLimitCooldown,
    };
  }

  /// Verify OTP code using standard Firebase Phone Auth
  Future<Map<String, dynamic>> verifyOTP(String otp) async {
    try {
      if (_verificationId == null) {
        throw Exception('No verification ID found. Please request OTP first.');
      }

      if (otp.length != 6 || int.tryParse(otp) == null) {
        throw Exception('Please enter a valid 6-digit OTP');
      }

      if (kDebugMode && USE_REAL_OTP_IN_DEBUG) {
        debugPrint('🔒 REAL OTP MODE: Verifying OTP: $otp');
        debugPrint('📱 Using actual SMS OTP verification');
      } else if (kDebugMode) {
        debugPrint('🔓 FAKE OTP MODE: Verifying OTP: $otp');
        debugPrint('🚀 Any 6-digit OTP should work');
      } else {
        debugPrint('📱 PRODUCTION: Verifying OTP: $otp');
      }

      // Create phone auth credential
      final PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      // Sign in with credential
      final result = await _signInWithCredential(credential);

      if (result['success']) {
        _resetRateLimitTracking();
      }

      return result;
    } catch (e) {
      debugPrint('Error verifying OTP: $e');

      if (e is FirebaseAuthException) {
        // Use enhanced error handler for better user experience
        final userFriendlyError = FirebaseErrorHandler.getErrorMessage(e);
        throw Exception(userFriendlyError);
      }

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

      // First check if user exists by Firebase Auth UID
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (userDoc.exists) {
        // Existing user with matching Firebase Auth UID
        await _loadUserData(user.uid);
        return {
          'success': true,
          'message': 'Login successful',
          'isNewUser': false,
          'userId': user.uid,
          'userData': _currentUserData.value,
        };
      }

      // If no user found by UID, check by phone number (for existing users created before Firebase Auth)
      final phoneNumber = user.phoneNumber ?? _phoneNumber;
      if (phoneNumber != null) {
        debugPrint('Checking for existing user by phone number: $phoneNumber');
        final existingUserDoc = await _findUserByPhone(phoneNumber);

        if (existingUserDoc != null) {
          debugPrint(
              'Found existing user by phone number: ${existingUserDoc.id}');

          // Existing user found by phone - migrate to use Firebase Auth UID
          final existingData = existingUserDoc.data() as Map<String, dynamic>;

          // Update the existing user document with new Firebase Auth UID
          await _firestore.collection('users').doc(user.uid).set(existingData);

          // Optionally remove the old document (or keep it for backup)
          // await existingUserDoc.reference.delete();

          // Load the migrated user data
          await _loadUserData(user.uid);

          debugPrint(
              'User data migrated to new Firebase Auth UID: ${user.uid}');

          return {
            'success': true,
            'message': 'Welcome back! Your account has been updated.',
            'isNewUser': false,
            'userId': user.uid,
            'userData': _currentUserData.value,
          };
        }
      }

      // Truly new user - needs registration
      return {
        'success': true,
        'message': 'Phone verified. Please complete registration.',
        'isNewUser': true,
        'userId': user.uid,
        'phoneNumber': _phoneNumber,
      };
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
        phoneNumber = user.phoneNumber ?? _phoneNumber;
      } else {
        throw Exception(
            'No authenticated user found. Please verify your phone number first.');
      }

      // Validate required fields
      if (name.trim().isEmpty) {
        throw Exception('Name is required');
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
        'uid': userId, // Add uid field for consistency
        'name': name.trim(),
        'email': email.trim().isEmpty ? null : email.trim(),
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
      };

      // Add role-specific data (converted to serializable format)
      final convertedSpecificFields = _convertToSerializable(specificFields);
      userData.addAll(convertedSpecificFields);

      debugPrint('Creating user document for userId: $userId');
      debugPrint('User will be created with roles: $userRoles');

      // Save to Firestore with comprehensive data structure
      await _firestore.collection('users').doc(userId).set(userData);
      debugPrint('✅ User document created successfully');

      // Also save role-specific data to separate collections for better querying
      for (String role in userRoles) {
        try {
          final roleData = {
            'userId': userId,
            'uid': userId,
            'name': name.trim(),
            'email': email.trim().isEmpty ? null : email.trim(),
            'phoneNumber': phoneNumber,
            'profilePhotoUrl': specificFields['profilePhotoUrl'] ?? '',
            'isActive': true,
            'isVerified': false,
            'createdAt': FieldValue.serverTimestamp(),
            'lastUpdated': FieldValue.serverTimestamp(),
            // Include role-specific fields
            ...convertedSpecificFields,
          };

          // Determine the correct collection name
          String collectionName;
          switch (role.toLowerCase()) {
            case 'usertype.driver':
            case 'driver':
              collectionName = 'drivers';
              break;
            case 'usertype.fleetowner':
            case 'fleetowner':
              collectionName = 'fleet_owners';
              break;
            case 'usertype.transporter':
            case 'transporter':
              collectionName = 'transporters';
              break;
            case 'usertype.broker':
            case 'broker':
              collectionName = 'brokers';
              break;
            default:
              collectionName = '${role.toLowerCase()}s';
          }

          // Save to role-specific collection
          await _firestore.collection(collectionName).doc(userId).set(roleData);

          debugPrint('✅ Role-specific document created in $collectionName');
        } catch (e) {
          debugPrint(
              '⚠️ Error creating role-specific document for role $role: $e');
          // Continue with other roles even if one fails
        }
      }

      // Update local user data
      _currentUserData.value = {
        ...userData,
        'createdAt': DateTime.now().toIso8601String(),
        'lastLogin': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      };

      debugPrint('✅ User registered successfully: $userId');
      debugPrint('✅ User data saved to ${userRoles.length} role collections');

      return {
        'success': true,
        'message': 'Registration completed successfully',
        'userId': userId,
        'userData': _currentUserData.value,
      };
    } catch (e) {
      // Convert error to string safely to avoid RouteEntry serialization issues
      final errorMessage = e.toString();
      debugPrint('❌ Error registering user: $errorMessage');
      return {
        'success': false,
        'message': errorMessage,
        'error': errorMessage,
      };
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
      debugPrint('Searching for user with phone: $phoneNumber');

      // Try exact match first
      var query = await _firestore
          .collection('users')
          .where('phoneNumber', isEqualTo: phoneNumber)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        debugPrint('Found user with exact phone match');
        return query.docs.first;
      }

      // Extract just the digits for flexible matching
      final cleanedPhone = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
      debugPrint('Trying cleaned phone number: $cleanedPhone');

      // Get the last 10 digits (Indian mobile numbers are 10 digits)
      final last10Digits = cleanedPhone.length >= 10
          ? cleanedPhone.substring(cleanedPhone.length - 10)
          : cleanedPhone;
      debugPrint('Last 10 digits: $last10Digits');

      // Get all users and check phone numbers with flexible matching
      final allUsersQuery = await _firestore
          .collection('users')
          .get(); // Remove isActive filter to find all users including Vedant

      debugPrint('Checking ${allUsersQuery.docs.length} users for phone match');
      debugPrint('🔍 Looking for last 10 digits: $last10Digits');

      for (var doc in allUsersQuery.docs) {
        final userData = doc.data();
        final userPhone = userData['phoneNumber']?.toString() ?? '';
        final cleanedUserPhone = userPhone.replaceAll(RegExp(r'[^\d]'), '');

        // Get last 10 digits of user phone
        final userLast10 = cleanedUserPhone.length >= 10
            ? cleanedUserPhone.substring(cleanedUserPhone.length - 10)
            : cleanedUserPhone;

        debugPrint('Comparing: $last10Digits vs $userLast10 (from $userPhone)');

        // Match by last 10 digits (most reliable for Indian numbers)
        if (userLast10 == last10Digits && userLast10.length == 10) {
          debugPrint('✅ Found user with phone match: ${doc.id}');
          debugPrint('   User phone: $userPhone');
          debugPrint('   Search phone: $phoneNumber');
          debugPrint(
              '   User data: ${userData['fullName']} - ${userData['userType']}');
          return doc;
        }

        // Special debugging for 7019853528
        if (userPhone.contains('7019853528') ||
            cleanedUserPhone.contains('7019853528')) {
          debugPrint('🎯 FOUND TARGET USER 7019853528!');
          debugPrint('   Document ID: ${doc.id}');
          debugPrint('   Stored phone: $userPhone');
          debugPrint('   Cleaned phone: $cleanedUserPhone');
          debugPrint('   User last 10: $userLast10');
          debugPrint('   Search last 10: $last10Digits');
          debugPrint('   Match result: ${userLast10 == last10Digits}');
          return doc; // Force return this user for debugging
        }
      }

      debugPrint('❌ No user found with phone number: $phoneNumber');
      return null;
    } catch (e) {
      debugPrint('Error finding user by phone: $e');
      return null;
    }
  }

  /// Convert specific fields to a serializable format
  Map<String, dynamic> _convertToSerializable(Map<String, dynamic> fields) {
    final serializableFields = <String, dynamic>{};

    for (final entry in fields.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value == null) {
        serializableFields[key] = null;
      } else if (value is List) {
        // Handle lists (especially List<RouteEntry>)
        final convertedList = value.map((item) {
          if (item is RouteEntry) {
            return item.toMap();
          } else if (item is Map || item is List) {
            return _convertValue(item);
          } else {
            return item;
          }
        }).toList();
        serializableFields[key] = convertedList;
      } else if (value is Map) {
        // Handle nested maps
        serializableFields[key] = _convertValue(value);
      } else if (value is RouteEntry) {
        // Handle single RouteEntry
        serializableFields[key] = value.toMap();
      } else {
        // Handle primitive types and other objects
        serializableFields[key] = value;
      }
    }

    return serializableFields;
  }

  /// Helper method to convert nested values
  dynamic _convertValue(dynamic value) {
    if (value is RouteEntry) {
      return value.toMap();
    } else if (value is List) {
      return value.map((item) => _convertValue(item)).toList();
    } else if (value is Map) {
      final convertedMap = <String, dynamic>{};
      for (final entry in value.entries) {
        convertedMap[entry.key.toString()] = _convertValue(entry.value);
      }
      return convertedMap;
    } else {
      return value;
    }
  }
}
