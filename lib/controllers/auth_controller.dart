import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/firebase_service.dart';
import '../utils/navigation_utils.dart';

class AuthController extends GetxController {
  static const String _prefsKey = 'isAuthenticated';
  static const String _lastLoginKey = 'lastLoginTimestamp';
  static const Duration _sessionDuration = Duration(days: 7);
  static const Duration _requestTimeout = Duration(seconds: 10);

  // Singleton pattern for easier access
  static AuthController get to => Get.find();

  // Auth service
  final AuthService _authService = AuthService();

  // Track initialization status
  final RxBool _isInitialized = false.obs;

  // Observable to track authentication state
  final RxBool _isAuthenticated = false.obs;

  // User data
  final Rx<Map<String, dynamic>> _userData = Rx<Map<String, dynamic>>({});

  // Verification ID for phone auth
  String? _verificationId;

  // Preferences for storing authentication state
  SharedPreferences? _prefs;
  final RxBool _isLoading = false.obs;

  // Getters
  bool get isInitialized => _isInitialized.value;
  bool get isAuthenticated => _isAuthenticated.value;
  Map<String, dynamic> get userData => _userData.value;
  bool get isLoading => _isLoading.value;
  String? get verificationId => _verificationId;

  // Initialize the controller
  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  // Initialize all required components
  Future<void> _initialize() async {
    try {
      // Initialize Firebase first
      final firebaseInitialized = await FirebaseService.initialize();
      if (!firebaseInitialized) {
        debugPrint(
            'Failed to initialize Firebase - auth functionality will be limited');
        return;
      }

      // Initialize AuthService
      await _authService.init();

      // Initialize preferences
      await _initPrefs();

      // Check session validity
      await _checkSessionValidity();

      // Setup auth state listener
      _setupAuthStateListener();

      _isInitialized.value = true;
    } catch (e) {
      debugPrint('Error initializing AuthController: $e');
      _isInitialized.value = false;
    }
  }

  // Check if the current session is still valid
  Future<void> _checkSessionValidity() async {
    if (_prefs == null) {
      await _initPrefs();
    }

    final lastLoginTimestamp = _prefs?.getInt(_lastLoginKey);
    if (lastLoginTimestamp != null) {
      final lastLogin = DateTime.fromMillisecondsSinceEpoch(lastLoginTimestamp);
      final now = DateTime.now();
      final sessionExpired = now.difference(lastLogin) > _sessionDuration;

      if (sessionExpired) {
        // Clear authentication state if session expired
        await _prefs?.remove(_prefsKey);
        await _prefs?.remove(_lastLoginKey);
        _isAuthenticated.value = false;
        await _authService.signOut();
      }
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

  // Listen to Firebase Auth state changes
  void _setupAuthStateListener() {
    _authService.authStateChanges.listen((User? user) {
      _isAuthenticated.value = user != null;
      if (user != null) {
        _loadUserData();
        _updateLastLoginTimestamp();
      } else {
        _userData.value = {};
      }
      _saveAuthState();
    });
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

  // Load user data from Firebase
  Future<void> _loadUserData() async {
    try {
      final userData = await _authService.getUserData();
      if (userData != null) {
        _userData.value = userData;

        // Fetch additional user data from Firestore
        await refreshUserData();
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  // Refresh and fetch complete user data from Firestore
  Future<void> refreshUserData() async {
    try {
      if (!_isInitialized.value) {
        debugPrint('AuthController not initialized - skipping refresh');
        return;
      }

      // Skip refresh if there's no authenticated user
      if (_authService.currentUser == null) {
        debugPrint('No authenticated user - skipping refresh');
        return;
      }

      _showLoading();

      final firebaseService = Get.find<FirebaseService>();

      // Get complete user profile using the new method
      final fullProfile = await firebaseService.getFullUserProfile();

      // Update user data with the complete profile
      if (fullProfile.isNotEmpty) {
        _userData.value = fullProfile;
      }

      _hideLoading();
    } catch (e) {
      _hideLoading();
      debugPrint('Error refreshing user data: $e');

      // Only show error message if we're initialized and there's a user
      if (_isInitialized.value && _authService.currentUser != null) {
        try {
          // Show error message to user
          NavigationUtils.showErrorSnackBar(
            Get.context!,
            message: 'Failed to refresh profile data. Please try again.',
          );
        } catch (snackbarError) {
          debugPrint('Failed to show snackbar: $snackbarError');
          // Fallback to console message if snackbar fails
          debugPrint('Failed to refresh profile data. Please try again.');
        }
      }
    }
  }

  // Helper method to show/hide loading dialog
  void _showLoading() {
    if (_isLoading.value || (Get.isDialogOpen ?? false)) return;

    _isLoading.value = true;
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );
    } catch (e) {
      debugPrint('Error showing loading dialog: $e');
    }
  }

  void _hideLoading() {
    if (!_isLoading.value) return;

    _isLoading.value = false;

    // Safely close dialog if it's open
    if (Get.isDialogOpen ?? false) {
      try {
        // Use Get.back directly instead of NavigationUtils
        Get.back();
      } catch (e) {
        debugPrint('Error closing dialog: $e');
      }
    }
  }

  // Enhanced Logout method with robust functionality
  Future<void> logout({bool forceLogout = false, String? reason}) async {
    try {
      bool shouldLogout = forceLogout;

      // Show confirmation dialog only if not forced
      if (!forceLogout) {
        final result = await _showLogoutConfirmationDialog();
        shouldLogout = result == true;
      }

      // If user confirmed logout or it's forced
      if (shouldLogout) {
        await _performLogout(reason: reason);
      }
    } catch (e) {
      debugPrint('Error initiating logout: $e');
      await _handleLogoutError(e, reason: reason);
    }
  }

  // Show enhanced logout confirmation dialog
  Future<bool?> _showLogoutConfirmationDialog() async {
    try {
      return await NavigationUtils.showDialog<bool>(
        context: Get.context!,
        builder: (context) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.logout, color: Colors.red, size: 24),
              SizedBox(width: 8),
              Text('Confirm Logout',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Are you sure you want to logout?'),
              SizedBox(height: 8),
              Text(
                'This will:',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 4),
              _buildLogoutWarningItem('• Clear your session data'),
              _buildLogoutWarningItem('• Remove stored credentials'),
              _buildLogoutWarningItem('• Return you to login screen'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child:
                  Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    } catch (e) {
      debugPrint('Error showing logout confirmation dialog: $e');
      return false;
    }
  }

  Widget _buildLogoutWarningItem(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: Text(
        text,
        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
      ),
    );
  }

  // Perform the actual logout with comprehensive cleanup
  Future<void> _performLogout({String? reason, int retryCount = 0}) async {
    const maxRetries = 3;

    try {
      _showLoading();

      // Log logout event for analytics (you can integrate with Firebase Analytics, etc.)
      await _logLogoutEvent(reason: reason);

      // Step 1: Clear local authentication state
      await _clearLocalAuthState();

      // Step 2: Sign out from Firebase with retry mechanism
      await _signOutWithRetry(maxRetries: maxRetries);

      // Step 3: Clear application caches and data
      await _clearApplicationData();

      // Step 4: Clear navigation history
      _clearNavigationState();

      // Step 5: Reset controllers and services
      await _resetApplicationState();

      _hideLoading();

      // Step 6: Show success message and navigate
      await _handleSuccessfulLogout();
    } catch (e) {
      _hideLoading();
      debugPrint('Error during logout (attempt ${retryCount + 1}): $e');

      // Retry logic
      if (retryCount < maxRetries) {
        await Future.delayed(Duration(seconds: 1));
        return _performLogout(reason: reason, retryCount: retryCount + 1);
      } else {
        await _handleLogoutError(e, reason: reason);
      }
    }
  }

  // Clear local authentication state
  Future<void> _clearLocalAuthState() async {
    try {
      if (_prefs == null) await _initPrefs();

      // Clear all auth-related preferences
      await _prefs?.remove(_prefsKey);
      await _prefs?.remove(_lastLoginKey);
      await _prefs?.remove('user_profile');
      await _prefs?.remove('auth_token');
      await _prefs?.remove('refresh_token');

      // Update reactive variables
      _isAuthenticated.value = false;
      _userData.value = {};
      _verificationId = null;

      debugPrint('Local auth state cleared successfully');
    } catch (e) {
      debugPrint('Error clearing local auth state: $e');
      throw LogoutException('Failed to clear local authentication data');
    }
  }

  // Sign out from Firebase with retry mechanism
  Future<void> _signOutWithRetry({int maxRetries = 3}) async {
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        await _authService.signOut();
        debugPrint('Firebase sign out successful');
        return;
      } catch (e) {
        debugPrint('Firebase sign out attempt $attempt failed: $e');

        if (attempt == maxRetries) {
          throw LogoutException(
              'Failed to sign out from Firebase after $maxRetries attempts');
        }

        // Wait before retry
        await Future.delayed(Duration(seconds: attempt));
      }
    }
  }

  // Clear application data and caches
  Future<void> _clearApplicationData() async {
    try {
      // Clear GetX storage if used
      // await GetStorage().erase(); // Uncomment if using GetStorage

      // Clear any cached data (implement based on your app's needs)
      // await _clearCachedImages();
      // await _clearTempFiles();

      debugPrint('Application data cleared successfully');
    } catch (e) {
      debugPrint('Error clearing application data: $e');
      // Don't throw here as this is not critical for logout
    }
  }

  // Clear navigation state
  void _clearNavigationState() {
    try {
      // Clear any navigation history or state
      Get.clearRouteTree();
      debugPrint('Navigation state cleared successfully');
    } catch (e) {
      debugPrint('Error clearing navigation state: $e');
      // Don't throw here as this is not critical
    }
  }

  // Reset application state
  Future<void> _resetApplicationState() async {
    try {
      // Reset other controllers/services if needed
      // Example: Reset theme controller, language controller, etc.

      // You can add specific controller resets here
      // Get.find<ThemeController>().reset();
      // Get.find<LanguageController>().reset();

      debugPrint('Application state reset successfully');
    } catch (e) {
      debugPrint('Error resetting application state: $e');
      // Don't throw here as this is not critical
    }
  }

  // Handle successful logout
  Future<void> _handleSuccessfulLogout() async {
    try {
      // Show success message
      Get.snackbar(
        'Logout Successful',
        'You have been logged out successfully',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
        duration: Duration(seconds: 2),
        icon: Icon(Icons.check_circle, color: Colors.white),
      );

      // Small delay for UX
      await Future.delayed(Duration(milliseconds: 500));

      // Navigate to login screen
      await Get.offAllNamed('/otp', arguments: {
        'fromLogout': true,
        'clearHistory': true,
      });

      debugPrint('Logout completed successfully');
    } catch (e) {
      debugPrint('Error in post-logout navigation: $e');
      // Even if navigation fails, try direct route change
      Get.offAllNamed('/otp');
    }
  }

  // Handle logout errors
  Future<void> _handleLogoutError(dynamic error, {String? reason}) async {
    try {
      String errorMessage = 'An error occurred during logout';

      if (error is LogoutException) {
        errorMessage = error.message;
      } else if (error is FirebaseAuthException) {
        errorMessage = 'Authentication error: ${error.message}';
      } else {
        errorMessage = 'Logout failed: ${error.toString()}';
      }

      // Log error for debugging
      debugPrint('Logout error: $errorMessage');

      // Show error dialog with retry option
      final shouldRetry = await _showLogoutErrorDialog(errorMessage);

      if (shouldRetry == true) {
        // Retry logout
        await logout(forceLogout: true, reason: 'retry_after_error');
      } else {
        // Force logout by clearing local data and navigating
        await _performForceLogout();
      }
    } catch (e) {
      debugPrint('Error handling logout error: $e');
      // Last resort - force logout
      await _performForceLogout();
    }
  }

  // Show logout error dialog with retry option
  Future<bool?> _showLogoutErrorDialog(String errorMessage) async {
    try {
      return await NavigationUtils.showDialog<bool>(
        context: Get.context!,
        builder: (context) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.error, color: Colors.red, size: 24),
              SizedBox(width: 8),
              Text('Logout Error', style: TextStyle(fontSize: 18)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(errorMessage),
              SizedBox(height: 12),
              Text(
                'Would you like to retry or force logout?',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child:
                  Text('Force Logout', style: TextStyle(color: Colors.orange)),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              child: Text('Retry'),
            ),
          ],
        ),
      );
    } catch (e) {
      debugPrint('Error showing logout error dialog: $e');
      return false;
    }
  }

  // Force logout by clearing everything locally
  Future<void> _performForceLogout() async {
    try {
      debugPrint('Performing force logout...');

      // Clear all local data
      await _clearLocalAuthState();
      await _clearApplicationData();
      _clearNavigationState();

      // Show warning message
      Get.snackbar(
        'Force Logout',
        'Local session cleared. You may need to check your connection.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange.withOpacity(0.8),
        colorText: Colors.white,
        duration: Duration(seconds: 3),
        icon: Icon(Icons.warning, color: Colors.white),
      );

      // Navigate to login
      await Get.offAllNamed('/otp', arguments: {
        'fromLogout': true,
        'forceLogout': true,
      });

      debugPrint('Force logout completed');
    } catch (e) {
      debugPrint('Error in force logout: $e');
      // Last resort - just navigate
      Get.offAllNamed('/otp');
    }
  }

  // Log logout event for analytics
  Future<void> _logLogoutEvent({String? reason}) async {
    try {
      final logData = {
        'event': 'user_logout',
        'timestamp': DateTime.now().toIso8601String(),
        'reason': reason ?? 'user_initiated',
        'user_id': _userData.value['uid'] ?? 'unknown',
        'session_duration': _calculateSessionDuration(),
      };

      // Log to console for debugging
      debugPrint('Logout event logged: $logData');

      // Here you can integrate with your analytics service
      // Examples:
      // await FirebaseAnalytics.instance.logEvent(name: 'logout', parameters: logData);
      // await AppAnalytics.logEvent('logout', logData);
    } catch (e) {
      debugPrint('Error logging logout event: $e');
      // Don't throw here as logging failure shouldn't block logout
    }
  }

  // Calculate session duration
  String _calculateSessionDuration() {
    try {
      final lastLoginTimestamp = _prefs?.getInt(_lastLoginKey);
      if (lastLoginTimestamp != null) {
        final lastLogin =
            DateTime.fromMillisecondsSinceEpoch(lastLoginTimestamp);
        final now = DateTime.now();
        final duration = now.difference(lastLogin);
        return '${duration.inMinutes} minutes';
      }
      return 'unknown';
    } catch (e) {
      return 'unknown';
    }
  }

  // Auto logout functionality for session expiry
  Future<void> autoLogout({required String reason}) async {
    debugPrint('Auto logout triggered: $reason');
    await logout(forceLogout: true, reason: 'auto_$reason');
  }

  // Check and handle session expiry
  Future<void> checkSessionExpiry() async {
    try {
      if (!_isAuthenticated.value) return;

      final lastLoginTimestamp = _prefs?.getInt(_lastLoginKey);
      if (lastLoginTimestamp != null) {
        final lastLogin =
            DateTime.fromMillisecondsSinceEpoch(lastLoginTimestamp);
        final now = DateTime.now();
        final sessionAge = now.difference(lastLogin);

        // Auto logout if session is too old
        if (sessionAge > _sessionDuration) {
          await autoLogout(reason: 'session_expired');
        }
        // Warn user if session is close to expiry (e.g., 1 hour before)
        else if (sessionAge > _sessionDuration - Duration(hours: 1)) {
          _showSessionExpiryWarning();
        }
      }
    } catch (e) {
      debugPrint('Error checking session expiry: $e');
    }
  }

  // Show session expiry warning
  void _showSessionExpiryWarning() {
    Get.snackbar(
      'Session Expiring Soon',
      'Your session will expire soon. Please save your work.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.orange.withOpacity(0.8),
      colorText: Colors.white,
      duration: Duration(seconds: 5),
      icon: Icon(Icons.access_time, color: Colors.white),
    );
  }

  // Request phone verification
  Future<void> requestPhoneVerification(String phoneNumber) async {
    if (_isLoading.value || !_isInitialized.value) return;

    try {
      _showLoading();

      await _authService.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto verification completed (Android only)
          await _signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          _hideLoading();
          NavigationUtils.showErrorSnackBar(
            Get.context!,
            message: 'Failed to verify phone number: ${e.message}',
          );
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _hideLoading();
          Get.toNamed('/otp-verification', arguments: {'phone': phoneNumber});
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      _hideLoading();
      NavigationUtils.showErrorSnackBar(
        Get.context!,
        message: 'Failed to send verification code: ${e.toString()}',
      );
    }
  }

  // Verify phone code
  Future<void> verifyPhoneCode(String smsCode) async {
    if (_isLoading.value || _verificationId == null || !_isInitialized.value)
      return;

    try {
      _showLoading();

      // Create credential
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: smsCode,
      );

      await _signInWithCredential(credential);
    } catch (e) {
      _hideLoading();
      NavigationUtils.showErrorSnackBar(
        Get.context!,
        message: 'Failed to verify code: ${e.toString()}',
      );
    }
  }

  // Sign in with credential
  Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
    try {
      // Sign in with credential
      await FirebaseAuth.instance.signInWithCredential(credential);

      await _loadUserData();
      _hideLoading();

      // Navigate to home or registration based on user data
      if (_userData.value.containsKey('name') &&
          _userData.value['name'] != null &&
          _userData.value['name'].toString().isNotEmpty) {
        await Get.offAllNamed('/home');
      } else {
        await Get.offAllNamed('/register');
      }
    } catch (e) {
      _hideLoading();
      NavigationUtils.showErrorSnackBar(
        Get.context!,
        message: 'Authentication failed: ${e.toString()}',
      );
    }
  }
}

class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);

  @override
  String toString() => message;
}

// Custom exception for logout operations
class LogoutException implements Exception {
  final String message;
  LogoutException(this.message);

  @override
  String toString() => message;
}
