import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_auth_service.dart';
import '../utils/navigation_utils.dart';
import '../utils/firebase_error_handler.dart';
import '../models/user_type.dart';
import '../routes/app_routes.dart';

class AuthControllerFirebase extends GetxController {
  final FirebaseAuthService _authService = Get.find<FirebaseAuthService>();

  // Observable properties
  final RxBool _isAuthenticated = false.obs;
  final RxBool _isLoading = false.obs;
  final RxString _currentPhoneNumber = ''.obs;
  final RxBool _otpSent = false.obs;
  final RxBool _isNewUser = false.obs;
  final RxMap<String, dynamic> _userData = <String, dynamic>{}.obs;

  // Private properties
  SharedPreferences? _prefs;
  String? _verificationId;
  static const String _prefsKey = 'is_authenticated';
  static const String _lastLoginKey = 'last_login_timestamp';
  static const Duration _sessionDuration = Duration(days: 7);

  // Singleton pattern for easier access
  static AuthControllerFirebase get to => Get.find();

  // Track initialization status
  final RxBool _isInitialized = false.obs;

  // Getters
  bool get isAuthenticated => _isAuthenticated.value;
  bool get isLoading => _isLoading.value;
  String get currentPhoneNumber => _currentPhoneNumber.value;
  bool get otpSent => _otpSent.value;
  bool get isNewUser => _isNewUser.value;
  Map<String, dynamic> get userData => _userData;
  bool get isInitialized => _isInitialized.value;

  // Initialize the controller
  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  // Initialize all required components
  Future<void> _initialize() async {
    try {
      // Initialize preferences
      await _initPrefs();

      // Setup auth state listener
      _setupAuthStateListener();

      _isInitialized.value = true;
      debugPrint('AuthControllerFirebase initialized successfully');
    } catch (e) {
      debugPrint('Error initializing AuthControllerFirebase: $e');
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

  // Send OTP
  Future<void> sendOTP(String phoneNumber) async {
    if (phoneNumber.isEmpty || phoneNumber.length != 10) {
      NavigationUtils.showErrorSnackBar(
        Get.context!,
        message: 'Please enter a valid 10-digit phone number',
      );
      return;
    }

    _showLoading('Sending OTP...');

    // Clean the phone number
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');

    // Production: No test number bypasses - all numbers go through proper verification

    try {
      // Check rate limiting status
      final rateLimitStatus = _authService.getRateLimitStatus();
      if (rateLimitStatus['isInCooldown']) {
        final Duration remaining = rateLimitStatus['remainingTime'];
        throw Exception(
            'Please wait ${remaining.inMinutes} minutes before trying again');
      }

      await _authService.sendOTP(
        phoneNumber: cleanPhone,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification completed (Android only)
          print('Auto-verification completed');
          _hideLoading();

          // Sign in with the credential using existing method
          try {
            final result = await _authService.verifyOTP('auto-verified');
            if (result['success']) {
              _currentPhoneNumber.value = cleanPhone;
              _otpSent.value = true;
              _setAuthenticatedState(true);

              NavigationUtils.showSuccessSnackBar(
                Get.context!,
                message: 'Phone number verified automatically',
              );

              // Navigate based on user status
              if (result['isNewUser']) {
                // For new users, navigate to role selection
                _isNewUser.value = true; // Ensure new user state is maintained
                NavigationUtils.showSuccessSnackBar(
                  Get.context!,
                  message: 'Please select your role(s).',
                );
                Get.toNamed(AppRoutes.ROLE_SELECTION);
              } else {
                Get.offAllNamed(AppRoutes.HOME);
              }
            }
          } catch (e) {
            print('Auto-verification sign-in failed: $e');
            NavigationUtils.showErrorSnackBar(
              Get.context!,
              message: 'Auto-verification failed. Please try manual OTP.',
            );
          }
        },
        verificationFailed: (FirebaseAuthException e) async {
          _hideLoading();

          // Use enhanced error handler for comprehensive error messages
          final errorMessage = FirebaseErrorHandler.getErrorMessage(e);
          final severity = FirebaseErrorHandler.getErrorSeverity(e);
          final suggestedAction = FirebaseErrorHandler.getSuggestedAction(e);

          // Log error details for debugging
          debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
          debugPrint('User-friendly message: $errorMessage');
          debugPrint('Error severity: $severity');
          debugPrint('Suggested action: $suggestedAction');

          // Show enhanced error with appropriate styling based on severity
          NavigationUtils.showEnhancedErrorSnackBar(
            Get.context!,
            message: errorMessage,
            severity: severity,
            suggestedAction: suggestedAction,
            onRetry: FirebaseErrorHandler.isRetryableError(e)
                ? () => sendOTP(cleanPhone)
                : null,
          );
        },
        codeSent: (String verificationId, int? resendToken) async {
          _currentPhoneNumber.value = cleanPhone;
          _otpSent.value = true;
          _verificationId = verificationId;

          _hideLoading();
          NavigationUtils.showSuccessSnackBar(
            Get.context!,
            message: 'OTP sent successfully to +91 $cleanPhone',
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) async {
          _verificationId = verificationId;
          print('Auto-retrieval timeout for verification ID: $verificationId');
        },
      );
    } catch (e) {
      _hideLoading();

      String errorMessage;
      if (e is FirebaseAuthException) {
        // Use enhanced error handler for Firebase Auth exceptions
        errorMessage = FirebaseErrorHandler.getErrorMessage(e);
        final severity = FirebaseErrorHandler.getErrorSeverity(e);

        debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
        debugPrint('User-friendly message: $errorMessage');
        debugPrint('Error severity: $severity');

        // For critical errors, show additional guidance
        if (severity == ErrorSeverity.critical) {
          Future.delayed(const Duration(seconds: 2), () {
            NavigationUtils.showErrorSnackBar(
              Get.context!,
              message: 'Please contact support if this issue persists.',
            );
          });
        }
      } else {
        // Handle non-Firebase exceptions
        errorMessage = e.toString().replaceAll('Exception: ', '');
        if (errorMessage.isEmpty) {
          errorMessage = 'An unexpected error occurred. Please try again.';
        }
      }

      // Show enhanced error with retry option for retryable errors
      NavigationUtils.showEnhancedErrorSnackBar(
        Get.context!,
        message: errorMessage,
        severity: e is FirebaseAuthException
            ? FirebaseErrorHandler.getErrorSeverity(e)
            : ErrorSeverity.error,
        onRetry: e is FirebaseAuthException &&
                FirebaseErrorHandler.isRetryableError(e)
            ? () => _retrySendOTP()
            : null,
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

      // Production: All OTP verification goes through Firebase Auth

      final result = await _authService.verifyOTP(otp);

      if (result['success']) {
        _isNewUser.value = result['isNewUser'] ?? false;

        if (_isNewUser.value) {
          // New user - store user data and set partial authentication state for role selection flow
          _userData.value = result['userData'] ?? {};
          _isNewUser.value = true; // Ensure new user state is maintained
          _hideLoading();
          NavigationUtils.showSuccessSnackBar(
            Get.context!,
            message: 'Phone verified! Please select your role(s).',
          );
          Get.toNamed(AppRoutes.ROLE_SELECTION);
        } else {
          // Existing user - login successful
          _userData.value = result['userData'] ?? {};
          _setAuthenticatedState(true);
          _hideLoading();
          NavigationUtils.showSuccessSnackBar(
            Get.context!,
            message: 'Login successful! Welcome back.',
          );
          Get.offAllNamed(AppRoutes.HOME);
        }
      } else {
        throw Exception(result['message'] ?? 'OTP verification failed');
      }
    } catch (e) {
      _hideLoading();
      
      String errorMessage;
      if (e is FirebaseAuthException) {
        // Use enhanced error handler for Firebase Auth exceptions
        errorMessage = FirebaseErrorHandler.getErrorMessage(e);
        final severity = FirebaseErrorHandler.getErrorSeverity(e);
        
        debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
        debugPrint('User-friendly message: $errorMessage');
        debugPrint('Error severity: $severity');
        
        // Show enhanced error with retry option for retryable errors
        NavigationUtils.showEnhancedErrorSnackBar(
          Get.context!,
          message: errorMessage,
          severity: severity,
          onRetry: FirebaseErrorHandler.isRetryableError(e) ? () => verifyOTP(otp) : null,
        );
      } else {
        // Handle non-Firebase exceptions
        errorMessage = e.toString().replaceAll('Exception: ', '');
        if (errorMessage.isEmpty) {
          errorMessage = 'An unexpected error occurred. Please try again.';
        }
        
        NavigationUtils.showEnhancedErrorSnackBar(
          Get.context!,
          message: errorMessage,
          severity: ErrorSeverity.error,
        );
      }
    }
  }

  // Retry sending OTP
  Future<void> _retrySendOTP() async {
    if (_currentPhoneNumber.value.isNotEmpty) {
      await sendOTP(_currentPhoneNumber.value);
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

      // Validate inputs before attempting registration
      if (name.trim().isEmpty) {
        throw Exception('Name is required');
      }

      if (!_authService.isAuthenticated && _authService.currentUser == null) {
        throw Exception('Please verify your phone number first');
      }

      final result = await _authService.registerUser(
        name: name,
        email: email,
        userType: userType,
        specificFields: specificFields,
      );

      if (result['success'] == true) {
        _userData.value = result['userData'] ?? {};
        _isNewUser.value = false;
        _setAuthenticatedState(
            true); // Set authentication state after successful registration

        _hideLoading();
        NavigationUtils.showSuccessSnackBar(
          Get.context!,
          message: 'Registration completed successfully! Welcome to ABTA.',
        );
        Get.offAllNamed(AppRoutes.HOME);
      } else {
        final errorMessage =
            result['message'] ?? result['error'] ?? 'Registration failed';
        throw Exception(errorMessage);
      }
    } catch (e) {
      _hideLoading();
      String errorMessage = e.toString();

      // Provide more user-friendly error messages
      if (errorMessage.contains('permission-denied')) {
        errorMessage =
            'Permission denied. Please verify your phone number and try again.';
      } else if (errorMessage.contains('network-request-failed')) {
        errorMessage =
            'Network error. Please check your internet connection and try again.';
      } else if (errorMessage.contains('No authenticated user found')) {
        errorMessage =
            'Authentication required. Please verify your phone number first.';
      } else if (errorMessage.contains('Name is required')) {
        errorMessage = 'Please enter your full name.';
      }

      NavigationUtils.showErrorSnackBar(
        Get.context!,
        message: errorMessage,
      );

      debugPrint('Registration error: $e');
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

  // Logout user
  Future<void> logout() async {
    try {
      _showLoading();

      await _authService.signOut();

      // Reset controller state
      _currentPhoneNumber.value = '';
      _otpSent.value = false;
      _isNewUser.value = false;
      _userData.value = {};

      _hideLoading();
      NavigationUtils.showSuccessSnackBar(
        Get.context!,
        message: 'Logged out successfully',
      );
      Get.offAllNamed(AppRoutes.SPLASH);
    } catch (e) {
      _hideLoading();
      NavigationUtils.showErrorSnackBar(
        Get.context!,
        message: e.toString(),
      );
    }
  }

  // Reset OTP state
  void resetOTPState() {
    _currentPhoneNumber.value = '';
    _otpSent.value = false;
    _isNewUser.value = false;
  }

  // Check if user session is valid
  bool isSessionValid() {
    try {
      if (_prefs == null) return false;

      final lastLogin = _prefs?.getInt(_lastLoginKey);
      if (lastLogin == null) return false;

      final lastLoginDate = DateTime.fromMillisecondsSinceEpoch(lastLogin);
      final now = DateTime.now();
      final difference = now.difference(lastLoginDate);

      return difference <= _sessionDuration && _isAuthenticated.value;
    } catch (e) {
      debugPrint('Error checking session validity: $e');
      return false;
    }
  }

  // Get user role
  String getUserRole() {
    final userRoles = _userData.value['userRoles'] as List<dynamic>?;
    if (userRoles != null && userRoles.isNotEmpty) {
      return userRoles.first.toString();
    }
    return _userData.value['userType']?.toString() ?? '';
  }

  // Get user roles
  List<String> getUserRoles() {
    final userRoles = _userData.value['userRoles'] as List<dynamic>?;
    if (userRoles != null) {
      return userRoles.map((role) => role.toString()).toList();
    }
    final userType = _userData.value['userType']?.toString();
    return userType != null ? [userType] : [];
  }

  // Check if user has specific role
  bool hasRole(String role) {
    final roles = getUserRoles();
    return roles.contains(role);
  }

  // Get user display name
  String getUserDisplayName() {
    return _userData.value['name']?.toString() ?? 'User';
  }

  // Get user phone number
  String getUserPhoneNumber() {
    return _userData.value['phoneNumber']?.toString() ?? '';
  }

  // Get user email
  String getUserEmail() {
    return _userData.value['email']?.toString() ?? '';
  }

  // Show loading indicator
  void _showLoading([String? message]) {
    _isLoading.value = true;
    if (message != null) {
      debugPrint(message);
    }
  }

  // Hide loading indicator
  void _hideLoading() {
    _isLoading.value = false;
  }

  // Helper methods
  void _setAuthenticatedState(bool value) {
    _isAuthenticated.value = value;
    if (value) {
      _saveAuthState();
    }
  }

  @override
  void onClose() {
    // Clean up resources
    super.onClose();
  }
}
