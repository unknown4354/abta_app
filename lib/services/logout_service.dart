import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../controllers/auth_controller_firebase.dart';
import '../services/firebase_auth_service.dart';

/// LogoutService handles secure logout operations
///
/// This service manages the logout process, including clearing user data,
/// invalidating sessions, and providing logout-related functionality.
class LogoutService extends GetxService {
  // Observable for tracking logout operations
  final RxBool _isLoggingOut = false.obs;
  final RxString _logoutReason = ''.obs;

  // Session timeout management
  final RxInt _sessionTimeRemaining = 0.obs;

  // Getters
  bool get isLoggingOut => _isLoggingOut.value;
  String get logoutReason => _logoutReason.value;
  RxInt get sessionTimeRemaining => _sessionTimeRemaining;

  @override
  void onInit() {
    super.onInit();
    debugPrint('LogoutService initialized');
  }

  /// Perform a standard logout
  Future<void> logout({String reason = 'user_initiated'}) async {
    try {
      _isLoggingOut.value = true;
      _logoutReason.value = reason;

      // Get the Firebase auth controller
      final authController = Get.find<AuthControllerFirebase>();

      // Perform the logout
      await authController.logout();

      // Clear any additional data
      await _clearNonEssentialPreferences();

      debugPrint('Logout completed successfully: $reason');
    } catch (e) {
      debugPrint('Error during logout: $e');
      rethrow;
    } finally {
      _isLoggingOut.value = false;
    }
  }

  /// Emergency logout for security reasons
  Future<void> emergencyLogout({required String reason}) async {
    try {
      _logoutReason.value = reason;

      // Force clear all data immediately
      await _clearAllUserData();

      // Navigate to welcome immediately
      Get.offAllNamed('/splash');

      debugPrint('Emergency logout performed: $reason');
    } catch (e) {
      debugPrint('Error during emergency logout: $e');
      // Even if there's an error, navigate to welcome for security
      Get.offAllNamed('/splash');
    }
  }

  /// Update last activity time (for session management)
  void updateLastActivityTime() {
    // This could be used for auto-logout based on inactivity
    // Implementation depends on your specific requirements
  }

  /// Schedule a logout after a certain duration
  void scheduleLogout(Duration delay, {String reason = 'scheduled'}) {
    Future.delayed(delay, () {
      logout(reason: reason);
    });
  }

  /// Clear non-essential preferences (keep app settings)
  Future<void> _clearNonEssentialPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // List of essential keys to keep
      const essentialKeys = [
        'app_language',
        'theme_mode',
        'first_time_user',
        'app_version',
        'first_language_selection_completed', // Keep language preference
      ];

      // Get all keys
      final allKeys = prefs.getKeys();

      // Remove non-essential keys
      for (String key in allKeys) {
        if (!essentialKeys.contains(key)) {
          await prefs.remove(key);
        }
      }
    } catch (e) {
      debugPrint('Error clearing non-essential preferences: $e');
    }
  }

  /// Clear all user data (for emergency logout)
  Future<void> _clearAllUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Clear auth-related data
      await prefs.remove('user_id');
      await prefs.remove('session_valid');
      await prefs.remove('session_timestamp');
      await prefs.remove('isAuthenticated');
      await prefs.remove('lastLoginTimestamp');

      // Clear any cached user data
      final authService = Get.find<FirebaseAuthService>();
      await authService.signOut();
    } catch (e) {
      debugPrint('Error clearing all user data: $e');
    }
  }

  /// Check if logout is safe (no pending operations)
  bool canLogoutSafely() {
    // Check if there are any critical operations in progress
    // This is a placeholder - implement based on your app's needs
    return !_isLoggingOut.value;
  }

  /// Show logout confirmation dialog
  Future<bool> showLogoutConfirmation() async {
    return await Get.dialog<bool>(
          AlertDialog(
            title: Text('confirm_logout'.tr),
            content: Text('are_you_sure_logout'.tr),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: Text('cancel'.tr),
              ),
              TextButton(
                onPressed: () => Get.back(result: true),
                child: Text('logout'.tr),
              ),
            ],
          ),
        ) ??
        false;
  }
}
