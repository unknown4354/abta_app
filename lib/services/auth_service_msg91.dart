import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_type.dart';
import '../models/user_model.dart';
import 'msg91_service.dart';
import 'firebase_service.dart';

class AuthServiceMSG91 extends GetxService {
  final MSG91Service _msg91Service = Get.find<MSG91Service>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Current user session
  final Rx<String?> _currentUserId = Rx<String?>(null);
  final Rx<Map<String, dynamic>> _currentUserData =
      Rx<Map<String, dynamic>>({});
  final RxBool _isAuthenticated = false.obs;

  // Current OTP session
  String? _currentSessionId;
  String? _currentPhoneNumber;

  // Getters
  String? get currentUserId => _currentUserId.value;
  Map<String, dynamic> get currentUserData => _currentUserData.value;
  bool get isAuthenticated => _isAuthenticated.value;
  String? get currentSessionId => _currentSessionId;
  String? get currentPhoneNumber => _currentPhoneNumber;

  @override
  void onInit() {
    super.onInit();
    _loadStoredSession();
  }

  /// Load stored authentication session
  Future<void> _loadStoredSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('user_id');
      final sessionValid = prefs.getBool('session_valid') ?? false;
      final sessionTimestamp = prefs.getInt('session_timestamp');

      if (userId != null && sessionValid && sessionTimestamp != null) {
        // Check if session is still valid (7 days)
        final sessionDate =
            DateTime.fromMillisecondsSinceEpoch(sessionTimestamp);
        final now = DateTime.now();
        final daysDifference = now.difference(sessionDate).inDays;

        if (daysDifference < 7) {
          await _authenticateUser(userId);
        } else {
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
      await prefs.setString('user_id', userId);
      await prefs.setBool('session_valid', true);
      await prefs.setInt(
          'session_timestamp', DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      debugPrint('Error storing session: $e');
    }
  }

  /// Clear stored authentication session
  Future<void> _clearStoredSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_id');
      await prefs.remove('session_valid');
      await prefs.remove('session_timestamp');

      _currentUserId.value = null;
      _currentUserData.value = {};
      _isAuthenticated.value = false;
    } catch (e) {
      debugPrint('Error clearing stored session: $e');
    }
  }

  /// Send OTP to phone number
  Future<Map<String, dynamic>> sendOTP(String phoneNumber) async {
    try {
      final result = await _msg91Service.sendOTP(phoneNumber);

      if (result['success']) {
        _currentSessionId = result['sessionId'];
        _currentPhoneNumber = result['phoneNumber'];

        return {
          'success': true,
          'message': 'OTP sent successfully',
          'sessionId': result['sessionId'],
        };
      } else {
        throw Exception(result['message'] ?? 'Failed to send OTP');
      }
    } catch (e) {
      debugPrint('Error sending OTP: $e');
      rethrow;
    }
  }

  /// Verify OTP and authenticate user
  Future<Map<String, dynamic>> verifyOTP(String otp) async {
    try {
      if (_currentSessionId == null) {
        throw Exception('No active OTP session. Please request OTP again.');
      }

      final result = await _msg91Service.verifyOTP(_currentSessionId!, otp);

      if (result['success']) {
        final phoneNumber = result['phoneNumber'];

        // Check if user exists in Firestore
        final userDoc = await _findUserByPhone(phoneNumber);

        if (userDoc != null) {
          // Existing user - authenticate
          await _authenticateUser(userDoc.id);
          await _updateLastLogin(userDoc.id);

          return {
            'success': true,
            'message': 'Login successful',
            'isNewUser': false,
            'userId': userDoc.id,
            'userData': _currentUserData.value,
          };
        } else {
          // New user - needs registration
          return {
            'success': true,
            'message': 'Phone verified. Please complete registration.',
            'isNewUser': true,
            'phoneNumber': phoneNumber,
            'sessionId': _currentSessionId,
          };
        }
      } else {
        throw Exception(result['message'] ?? 'OTP verification failed');
      }
    } catch (e) {
      debugPrint('Error verifying OTP: $e');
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
      if (_currentSessionId == null || _currentPhoneNumber == null) {
        throw Exception(
            'No verified phone session. Please verify phone first.');
      }

      // Verify the session is still valid and verified
      if (!_msg91Service.isSessionVerified(_currentSessionId!)) {
        throw Exception('Phone verification expired. Please verify again.');
      }

      // Create user document
      final userDoc = _firestore.collection('users').doc();
      final userId = userDoc.id;

      final userData = {
        'id': userId,
        'name': name,
        'email': email,
        'phoneNumber': _currentPhoneNumber,
        'userType': userType.toString(),
        'specificFields': specificFields,
        'emailVerified': false,
        'phoneVerified': true,
        'createdAt': FieldValue.serverTimestamp(),
        'lastLogin': FieldValue.serverTimestamp(),
        'isActive': true,
      };

      // Store user data in Firestore
      await userDoc.set(userData);

      // Authenticate the new user
      await _authenticateUser(userId);

      return {
        'success': true,
        'message': 'Registration successful',
        'userId': userId,
        'userData': _currentUserData.value,
      };
    } catch (e) {
      debugPrint('Error registering user: $e');
      rethrow;
    }
  }

  /// Find user by phone number
  Future<DocumentSnapshot?> _findUserByPhone(String phoneNumber) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('phoneNumber', isEqualTo: phoneNumber)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return querySnapshot.docs.first;
      }
      return null;
    } catch (e) {
      debugPrint('Error finding user by phone: $e');
      return null;
    }
  }

  /// Authenticate user with user ID
  Future<void> _authenticateUser(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();

      if (userDoc.exists) {
        final data = userDoc.data() as Map<String, dynamic>;

        // Check if user is active
        if (data['isActive'] != true) {
          throw Exception('User account is deactivated');
        }

        _currentUserId.value = userId;
        _currentUserData.value = data;
        _isAuthenticated.value = true;

        await _storeSession(userId);

        debugPrint('User authenticated successfully: $userId');
      } else {
        throw Exception('User not found');
      }
    } catch (e) {
      debugPrint('Error authenticating user: $e');
      rethrow;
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
      // Don't throw error for this non-critical operation
    }
  }

  /// Resend OTP
  Future<Map<String, dynamic>> resendOTP() async {
    try {
      if (_currentSessionId == null) {
        throw Exception('No active session. Please start over.');
      }

      final result = await _msg91Service.resendOTP(_currentSessionId!);

      if (result['success']) {
        _currentSessionId = result['sessionId'];
        return {
          'success': true,
          'message': 'OTP resent successfully',
        };
      } else {
        throw Exception(result['message'] ?? 'Failed to resend OTP');
      }
    } catch (e) {
      debugPrint('Error resending OTP: $e');
      rethrow;
    }
  }

  /// Sign out user
  Future<void> signOut() async {
    try {
      await _clearStoredSession();
      _currentSessionId = null;
      _currentPhoneNumber = null;

      debugPrint('User signed out successfully');
    } catch (e) {
      debugPrint('Error signing out: $e');
      rethrow;
    }
  }

  /// Update user profile
  Future<void> updateUserProfile(Map<String, dynamic> updates) async {
    try {
      if (!_isAuthenticated.value || _currentUserId.value == null) {
        throw Exception('User not authenticated');
      }

      // Add update timestamp
      updates['updatedAt'] = FieldValue.serverTimestamp();

      await _firestore
          .collection('users')
          .doc(_currentUserId.value)
          .update(updates);

      // Refresh user data
      await _authenticateUser(_currentUserId.value!);
    } catch (e) {
      debugPrint('Error updating user profile: $e');
      rethrow;
    }
  }

  /// Get user profile
  Future<Map<String, dynamic>?> getUserProfile([String? userId]) async {
    try {
      final targetUserId = userId ?? _currentUserId.value;
      if (targetUserId == null) return null;

      final userDoc =
          await _firestore.collection('users').doc(targetUserId).get();

      if (userDoc.exists) {
        return userDoc.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint('Error getting user profile: $e');
      return null;
    }
  }

  /// Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking email existence: $e');
      return false;
    }
  }

  /// Check if phone exists
  Future<bool> phoneExists(String phoneNumber) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('phoneNumber', isEqualTo: phoneNumber)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint('Error checking phone existence: $e');
      return false;
    }
  }
}
