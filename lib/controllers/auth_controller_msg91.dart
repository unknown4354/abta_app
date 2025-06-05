import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service_msg91.dart';
import '../services/msg91_service.dart';
import '../utils/navigation_utils.dart';
import '../models/user_type.dart';
import '../routes/app_routes.dart';

class AuthControllerMSG91 extends GetxController {
  static const String _prefsKey = 'isAuthenticated';
  static const String _lastLoginKey = 'lastLoginTimestamp';
  static const Duration _sessionDuration = Duration(days: 7);

  // Singleton pattern for easier access
  static AuthControllerMSG91 get to => Get.find();

  // Services
  late final AuthServiceMSG91 _authService;
  late final MSG91Service _msg91Service;

  // Track initialization status
  final RxBool _isInitialized = false.obs;

  // Observable to track authentication state
  final RxBool _isAuthenticated = false.obs;

  // User data
  final Rx<Map<String, dynamic>> _userData = Rx<Map<String, dynamic>>({});

  // OTP verification state
  final RxString _currentPhoneNumber = ''.obs;
  final RxString _currentSessionId = ''.obs;
  final RxBool _otpSent = false.obs;
  final RxBool _isNewUser = false.obs;

  // Preferences for storing authentication state
  SharedPreferences? _prefs;
  final RxBool _isLoading = false.obs;

  // Getters
  bool get isInitialized => _isInitialized.value;
  bool get isAuthenticated => _isAuthenticated.value;
  Map<String, dynamic> get userData => _userData.value;
  bool get isLoading => _isLoading.value;
  String get currentPhoneNumber => _currentPhoneNumber.value;
  String get currentSessionId => _currentSessionId.value;
  bool get otpSent => _otpSent.value;
  bool get isNewUser => _isNewUser.value;

  // Initialize the controller
  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  // Initialize all required components
  Future<void> _initialize() async {
    try {
      // Initialize services
      _msg91Service = Get.put(MSG91Service());
      _authService = Get.put(AuthServiceMSG91());

      // Initialize preferences
      await _initPrefs();

      // Setup auth state listener
      _setupAuthStateListener();

      _isInitialized.value = true;
      debugPrint('AuthControllerMSG91 initialized successfully');
    } catch (e) {
      debugPrint('Error initializing AuthControllerMSG91: $e');
      _isInitialized.value = false;
    }
  }

  // Initialize shared preferences
  Future<void> _initPrefs() async {
    if (_prefs != null) return;

    try {
      _prefs = await SharedPreferences.getInstance();
      // Load authentication state if it exists
      final isAuth = _prefs?.getBool(_prefsKey) ?? false;
      _isAuthenticated.value = isAuth;
    } catch (e) {
      debugPrint('Error initializing preferences: $e');
    }
  }

  // Listen to authentication state changes
  void _setupAuthStateListener() {
    // Check auth state initially
    _syncAuthState();

    // Listen to authentication changes using a less frequent timer
    Timer.periodic(Duration(seconds: 5), (timer) {
      if (!_isInitialized.value) return;
      _syncAuthState();
    });
  }

  // Sync authentication state between services
  void _syncAuthState() {
    final isAuth = _authService.isAuthenticated;
    if (_isAuthenticated.value != isAuth) {
      _isAuthenticated.value = isAuth;
      if (isAuth) {
        _userData.value = _authService.currentUserData;
        _updateLastLoginTimestamp();
      } else {
        _userData.value = {};
      }
      _saveAuthState();
    }

    // Update user data if changed
    final currentData = _authService.currentUserData;
    if (_userData.value != currentData) {
      _userData.value = currentData;
    }
  }

  // Update the last login timestamp
  Future<void> _updateLastLoginTimestamp() async {
    try {
      if (_prefs == null) {
        await _initPrefs();
      }
      final now = DateTime.now().millisecondsSinceEpoch;
      await _prefs?.setInt(_lastLoginKey, now);
    } catch (e) {
      debugPrint('Error updating last login timestamp: $e');
    }
  }

  // Save authentication state
  Future<void> _saveAuthState() async {
    try {
      if (_prefs == null) {
        await _initPrefs();
      }
      await _prefs?.setBool(_prefsKey, _isAuthenticated.value);
      if (_isAuthenticated.value) {
        await _updateLastLoginTimestamp();
      }
    } catch (e) {
      debugPrint('Error saving auth state: $e');
    }
  }

  // Send OTP to phone number
  Future<void> sendOTP(String phoneNumber) async {
    try {
      _showLoading();

      // Clean phone number
      final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');

      if (cleanPhone.length != 10) {
        throw Exception('Please enter a valid 10-digit phone number');
      }

      final result = await _authService.sendOTP(cleanPhone);

      if (result['success']) {
        _currentPhoneNumber.value = cleanPhone;
        _currentSessionId.value = result['sessionId'];
        _otpSent.value = true;

        _hideLoading();
        NavigationUtils.showSuccessSnackBar(
          Get.context!,
          message: 'OTP sent successfully to +91 $cleanPhone',
        );
      } else {
        throw Exception(result['message'] ?? 'Failed to send OTP');
      }
    } catch (e) {
      _hideLoading();
      NavigationUtils.showErrorSnackBar(
        Get.context!,
        message: e.toString(),
      );
    }
  }

  // Verify OTP
  Future<void> verifyOTP(String otp) async {
    try {
      _showLoading();

      if (otp.length != 6 || int.tryParse(otp) == null) {
        throw Exception('Please enter a valid 6-digit OTP');
      }

      final result = await _authService.verifyOTP(otp);

      if (result['success']) {
        _hideLoading();

        if (result['isNewUser']) {
          // New user - navigate to registration
          _isNewUser.value = true;
          await Get.offAllNamed(AppRoutes.REGISTER, arguments: {
            'phoneNumber': result['phoneNumber'],
            'sessionId': result['sessionId'],
          });
        } else {
          // Existing user - navigate to home
          _isNewUser.value = false;

          // Force sync authentication state
          _syncAuthState();

          NavigationUtils.showSuccessSnackBar(
            Get.context!,
            message: 'Login successful!',
          );

          // Small delay to ensure snackbar shows and state is synced
          await Future.delayed(const Duration(milliseconds: 500));
          await Get.offAllNamed(AppRoutes.HOME);
        }
      } else {
        throw Exception(result['message'] ?? 'OTP verification failed');
      }
    } catch (e) {
      _hideLoading();
      NavigationUtils.showErrorSnackBar(
        Get.context!,
        message: e.toString(),
      );
    }
  }

  // Resend OTP
  Future<void> resendOTP() async {
    try {
      _showLoading();

      final result = await _authService.resendOTP();

      if (result['success']) {
        _hideLoading();
        NavigationUtils.showSuccessSnackBar(
          Get.context!,
          message: 'OTP resent successfully',
        );
      } else {
        throw Exception(result['message'] ?? 'Failed to resend OTP');
      }
    } catch (e) {
      _hideLoading();
      NavigationUtils.showErrorSnackBar(
        Get.context!,
        message: e.toString(),
      );
    }
  }

  // Register new user
  Future<void> registerUser({
    required String name,
    required String email,
    required UserType userType,
    required Map<String, dynamic> specificFields,
  }) async {
    try {
      _showLoading();

      // Validate inputs
      if (name.trim().isEmpty) {
        throw Exception('Name is required');
      }

      if (email.trim().isEmpty || !GetUtils.isEmail(email)) {
        throw Exception('Please enter a valid email address');
      }

      // Check if email already exists
      final emailExists = await _authService.emailExists(email);
      if (emailExists) {
        throw Exception('Email already exists. Please use a different email.');
      }

      final result = await _authService.registerUser(
        name: name.trim(),
        email: email.trim(),
        userType: userType,
        specificFields: specificFields,
      );

      if (result['success']) {
        _hideLoading();

        // Force sync authentication state
        _syncAuthState();

        NavigationUtils.showSuccessSnackBar(
          Get.context!,
          message: 'Registration successful! Welcome to ABTA.',
        );

        // Small delay to ensure snackbar shows and state is synced
        await Future.delayed(const Duration(milliseconds: 500));
        await Get.offAllNamed(AppRoutes.HOME);
      } else {
        throw Exception(result['message'] ?? 'Registration failed');
      }
    } catch (e) {
      _hideLoading();
      NavigationUtils.showErrorSnackBar(
        Get.context!,
        message: e.toString(),
      );
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      _showLoading();

      await _authService.signOut();

      // Clear local state
      _currentPhoneNumber.value = '';
      _currentSessionId.value = '';
      _otpSent.value = false;
      _isNewUser.value = false;

      _hideLoading();
      NavigationUtils.showSuccessSnackBar(
        Get.context!,
        message: 'Signed out successfully',
      );

      await Get.offAllNamed(AppRoutes.LOGIN);
    } catch (e) {
      _hideLoading();
      NavigationUtils.showErrorSnackBar(
        Get.context!,
        message: 'Error signing out: ${e.toString()}',
      );
    }
  }

  // Update user profile
  Future<void> updateUserProfile(Map<String, dynamic> updates) async {
    try {
      _showLoading();

      await _authService.updateUserProfile(updates);

      _hideLoading();
      NavigationUtils.showSuccessSnackBar(
        Get.context!,
        message: 'Profile updated successfully',
      );
    } catch (e) {
      _hideLoading();
      NavigationUtils.showErrorSnackBar(
        Get.context!,
        message: 'Error updating profile: ${e.toString()}',
      );
    }
  }

  // Reset OTP state (for going back to phone input)
  void resetOTPState() {
    _otpSent.value = false;
    _currentPhoneNumber.value = '';
    _currentSessionId.value = '';
    _isNewUser.value = false;
  }

  // Show loading
  void _showLoading() {
    _isLoading.value = true;
  }

  // Hide loading
  void _hideLoading() {
    _isLoading.value = false;
  }

  // Check if user data is complete
  bool isUserDataComplete() {
    final data = _userData.value;
    return data.containsKey('name') &&
        data.containsKey('email') &&
        data.containsKey('userType') &&
        data['name'] != null &&
        data['email'] != null &&
        data['userType'] != null &&
        data['name'].toString().isNotEmpty &&
        data['email'].toString().isNotEmpty;
  }

  // Get user display name
  String getDisplayName() {
    final data = _userData.value;
    if (data.containsKey('name') && data['name'] != null) {
      return data['name'].toString();
    }
    if (data.containsKey('phoneNumber') && data['phoneNumber'] != null) {
      return '+91 ${data['phoneNumber']}';
    }
    return 'User';
  }

  // Get user type
  UserType? getUserType() {
    final data = _userData.value;
    if (data.containsKey('userType') && data['userType'] != null) {
      final userTypeString = data['userType'].toString();
      for (UserType type in UserType.values) {
        if (type.toString() == userTypeString) {
          return type;
        }
      }
    }
    return null;
  }

  // Refresh user data manually
  Future<void> refreshUserData() async {
    try {
      if (!_isAuthenticated.value || _userData.value.isEmpty) {
        return;
      }

      _showLoading();

      // Get the latest user data from the auth service
      final latestData = await _authService.getUserProfile();
      if (latestData != null) {
        _userData.value = latestData;
      }

      _hideLoading();
    } catch (e) {
      _hideLoading();
      debugPrint('Error refreshing user data: $e');
      NavigationUtils.showErrorSnackBar(
        Get.context!,
        message: 'Error refreshing user data: ${e.toString()}',
      );
    }
  }

  // Logout alias for signOut (for backward compatibility)
  Future<void> logout() async {
    return await signOut();
  }

  @override
  void onClose() {
    super.onClose();
  }
}
