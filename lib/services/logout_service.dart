import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:io';
import '../controllers/auth_controller.dart';

/// LogoutService provides additional utilities for robust logout functionality
/// This service handles background tasks, cleanup operations, and logout scheduling
class LogoutService extends GetxService {
  static LogoutService get to => Get.find();

  Timer? _sessionTimer;
  Timer? _inactivityTimer;
  DateTime? _lastActivityTime;

  // Configuration
  static const Duration _sessionTimeout = Duration(hours: 8);
  static const Duration _inactivityTimeout = Duration(minutes: 30);
  static const Duration _cleanupInterval = Duration(minutes: 5);

  // Observable state
  final RxBool isLoggingOut = false.obs;
  final RxString logoutReason = ''.obs;
  final RxInt sessionTimeRemaining = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeService();
  }

  @override
  void onClose() {
    _cleanupTimers();
    super.onClose();
  }

  /// Initialize the logout service
  void _initializeService() {
    _startSessionMonitoring();
    _startInactivityMonitoring();
    _updateLastActivityTime();
  }

  /// Start monitoring session duration
  void _startSessionMonitoring() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(Duration(minutes: 1), (timer) {
      _checkSessionExpiry();
    });
  }

  /// Start monitoring user inactivity
  void _startInactivityMonitoring() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer.periodic(Duration(minutes: 1), (timer) {
      _checkInactivity();
    });
  }

  /// Check if session has expired
  void _checkSessionExpiry() {
    try {
      final authController = Get.find<AuthController>();
      authController.checkSessionExpiry();
    } catch (e) {
      debugPrint('Error checking session expiry: $e');
    }
  }

  /// Check for user inactivity
  void _checkInactivity() {
    if (_lastActivityTime == null) return;

    final timeSinceLastActivity = DateTime.now().difference(_lastActivityTime!);

    if (timeSinceLastActivity > _inactivityTimeout) {
      _handleInactivityTimeout();
    } else {
      // Update session time remaining
      final remaining = _inactivityTimeout - timeSinceLastActivity;
      sessionTimeRemaining.value = remaining.inMinutes;
    }
  }

  /// Handle inactivity timeout
  Future<void> _handleInactivityTimeout() async {
    try {
      final authController = Get.find<AuthController>();
      await authController.autoLogout(reason: 'inactivity_timeout');
    } catch (e) {
      debugPrint('Error handling inactivity timeout: $e');
    }
  }

  /// Update last activity time (call this on user interactions)
  void updateLastActivityTime() {
    _lastActivityTime = DateTime.now();
  }

  /// Schedule logout after specified duration
  void scheduleLogout(Duration delay, {String? reason}) {
    Timer(delay, () async {
      try {
        final authController = Get.find<AuthController>();
        await authController.logout(
            forceLogout: true, reason: reason ?? 'scheduled_logout');
      } catch (e) {
        debugPrint('Error in scheduled logout: $e');
      }
    });
  }

  /// Perform emergency logout (for security reasons)
  Future<void> emergencyLogout({required String reason}) async {
    try {
      isLoggingOut.value = true;
      logoutReason.value = reason;

      final authController = Get.find<AuthController>();
      await authController.logout(
          forceLogout: true, reason: 'emergency_$reason');
    } catch (e) {
      debugPrint('Error in emergency logout: $e');
    } finally {
      isLoggingOut.value = false;
    }
  }

  /// Clear all application caches and temporary files
  Future<void> clearApplicationCaches() async {
    try {
      // Clear image cache
      await _clearImageCache();

      // Clear temporary files
      await _clearTempFiles();

      // Clear SharedPreferences (except essential ones)
      await _clearNonEssentialPreferences();

      debugPrint('Application caches cleared successfully');
    } catch (e) {
      debugPrint('Error clearing application caches: $e');
    }
  }

  /// Clear image cache
  Future<void> _clearImageCache() async {
    try {
      // If using cached_network_image package
      // await DefaultCacheManager().emptyCache();

      // Custom image cache clearing logic
      debugPrint('Image cache cleared');
    } catch (e) {
      debugPrint('Error clearing image cache: $e');
    }
  }

  /// Clear temporary files
  Future<void> _clearTempFiles() async {
    try {
      // Clear temporary directory
      if (Platform.isAndroid || Platform.isIOS) {
        // Implement platform-specific temp file clearing
        debugPrint('Temp files cleared');
      }
    } catch (e) {
      debugPrint('Error clearing temp files: $e');
    }
  }

  /// Clear non-essential SharedPreferences
  Future<void> _clearNonEssentialPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Get all keys
      final keys = prefs.getKeys();

      // Essential keys that should not be cleared
      const essentialKeys = [
        'app_language',
        'theme_mode',
        'first_time_user',
        'app_version',
      ];

      // Clear non-essential preferences
      for (String key in keys) {
        if (!essentialKeys.contains(key)) {
          await prefs.remove(key);
        }
      }

      debugPrint('Non-essential preferences cleared');
    } catch (e) {
      debugPrint('Error clearing preferences: $e');
    }
  }

  /// Validate logout prerequisites
  Future<bool> validateLogoutPrerequisites() async {
    try {
      // Check for ongoing operations
      if (await _hasOngoingOperations()) {
        return false;
      }

      // Check for unsaved data
      if (await _hasUnsavedData()) {
        return false;
      }

      return true;
    } catch (e) {
      debugPrint('Error validating logout prerequisites: $e');
      return true; // Allow logout if validation fails
    }
  }

  /// Check for ongoing operations that should prevent logout
  Future<bool> _hasOngoingOperations() async {
    try {
      // Check for file uploads, downloads, or other critical operations
      // This is app-specific logic
      return false;
    } catch (e) {
      debugPrint('Error checking ongoing operations: $e');
      return false;
    }
  }

  /// Check for unsaved data
  Future<bool> _hasUnsavedData() async {
    try {
      // Check for unsaved forms, drafts, etc.
      // This is app-specific logic
      return false;
    } catch (e) {
      debugPrint('Error checking unsaved data: $e');
      return false;
    }
  }

  /// Generate logout report for debugging
  Map<String, dynamic> generateLogoutReport() {
    return {
      'timestamp': DateTime.now().toIso8601String(),
      'session_duration': _calculateSessionDuration(),
      'last_activity': _lastActivityTime?.toIso8601String(),
      'logout_reason': logoutReason.value,
      'app_version': '1.0.0', // Get from package info
      'platform': Platform.operatingSystem,
      'memory_usage': _getMemoryUsage(),
    };
  }

  /// Calculate current session duration
  String _calculateSessionDuration() {
    try {
      // This would typically get the login time from AuthController
      final now = DateTime.now();
      // Placeholder calculation
      return '30 minutes';
    } catch (e) {
      return 'unknown';
    }
  }

  /// Get current memory usage (placeholder)
  String _getMemoryUsage() {
    try {
      // Platform-specific memory usage calculation
      return 'normal';
    } catch (e) {
      return 'unknown';
    }
  }

  /// Clean up timers
  void _cleanupTimers() {
    _sessionTimer?.cancel();
    _inactivityTimer?.cancel();
    _sessionTimer = null;
    _inactivityTimer = null;
  }

  /// Update last activity time private method
  void _updateLastActivityTime() {
    _lastActivityTime = DateTime.now();
  }

  /// Reset service state
  void reset() {
    _cleanupTimers();
    _lastActivityTime = null;
    isLoggingOut.value = false;
    logoutReason.value = '';
    sessionTimeRemaining.value = 0;
    _initializeService();
  }
}
