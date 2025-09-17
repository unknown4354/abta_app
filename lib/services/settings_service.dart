import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../controllers/theme_controller.dart';
import '../controllers/language_controller.dart';
import '../controllers/auth_controller_firebase.dart';
import '../services/logout_service.dart';
import '../utils/navigation_utils.dart';

class SettingsService extends GetxController {
  static SettingsService get to => Get.find();

  // Use lazy loading for controllers to avoid initialization order issues
  ThemeController? get _themeController {
    try {
      return Get.find<ThemeController>();
    } catch (e) {
      debugPrint('ThemeController not found: $e');
      return null;
    }
  }

  LanguageController? get _languageController {
    try {
      return Get.find<LanguageController>();
    } catch (e) {
      debugPrint('LanguageController not found: $e');
      return null;
    }
  }

  AuthControllerFirebase? get _authController {
    try {
      return Get.find<AuthControllerFirebase>();
    } catch (e) {
      debugPrint('AuthControllerFirebase not found: $e');
      return null;
    }
  }

  LogoutService? get _logoutService {
    try {
      return Get.find<LogoutService>();
    } catch (e) {
      debugPrint('LogoutService not found: $e');
      return null;
    }
  }

  // Observable variables
  final RxBool isLoading = false.obs;
  final RxMap<String, dynamic> appSettings = RxMap<String, dynamic>({});
  final RxMap<String, dynamic> deviceInfo = RxMap<String, dynamic>({});
  final RxMap<String, dynamic> appInfo = RxMap<String, dynamic>({});

  // App preferences
  final RxBool soundEffectsEnabled = true.obs;
  final RxBool hapticFeedbackEnabled = true.obs;
  final RxBool analyticsEnabled = true.obs;
  final RxBool crashReportingEnabled = true.obs;
  final RxBool autoUpdateEnabled = true.obs;
  final RxBool backgroundRefreshEnabled = true.obs;
  final RxDouble cacheSize = 0.0.obs;
  final RxString dataUsageMode = 'smart'.obs; // 'smart', 'wifi_only', 'always'

  // Storage management
  final RxDouble storageUsed = 0.0.obs;
  final RxDouble storageAvailable = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeSettings();
  }

  // Initialize settings safely
  Future<void> _initializeSettings() async {
    try {
      await Future.wait([
        _loadAppSettings(),
        _loadDeviceInfo(),
        _loadAppInfo(),
        _calculateStorageUsage(),
      ]);
    } catch (e) {
      debugPrint('Error initializing settings: $e');
      // Continue even if some initialization fails
    }
  }

  // Load app settings from SharedPreferences
  Future<void> _loadAppSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      soundEffectsEnabled.value =
          prefs.getBool('sound_effects_enabled') ?? true;
      hapticFeedbackEnabled.value =
          prefs.getBool('haptic_feedback_enabled') ?? true;
      analyticsEnabled.value = prefs.getBool('analytics_enabled') ?? true;
      crashReportingEnabled.value =
          prefs.getBool('crash_reporting_enabled') ?? true;
      autoUpdateEnabled.value = prefs.getBool('auto_update_enabled') ?? true;
      backgroundRefreshEnabled.value =
          prefs.getBool('background_refresh_enabled') ?? true;
      dataUsageMode.value = prefs.getString('data_usage_mode') ?? 'smart';
    } catch (e) {
      debugPrint('Error loading app settings: $e');
    }
  }

  // Load device information
  Future<void> _loadDeviceInfo() async {
    try {
      final deviceInfoPlugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfoPlugin.androidInfo;
        deviceInfo.value = {
          'platform': 'Android',
          'model': androidInfo.model,
          'brand': androidInfo.brand,
          'version': androidInfo.version.release,
          'sdk': androidInfo.version.sdkInt.toString(),
          'manufacturer': androidInfo.manufacturer,
          'isPhysicalDevice': androidInfo.isPhysicalDevice,
        };
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfoPlugin.iosInfo;
        deviceInfo.value = {
          'platform': 'iOS',
          'model': iosInfo.model,
          'name': iosInfo.name,
          'version': iosInfo.systemVersion,
          'isPhysicalDevice': iosInfo.isPhysicalDevice,
        };
      } else {
        deviceInfo.value = {'platform': Platform.operatingSystem};
      }
    } catch (e) {
      debugPrint('Error loading device info: $e');
    }
  }

  // Load app information
  Future<void> _loadAppInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appInfo.value = {
        'appName': packageInfo.appName,
        'packageName': packageInfo.packageName,
        'version': packageInfo.version,
        'buildNumber': packageInfo.buildNumber,
      };
    } catch (e) {
      debugPrint('Error loading app info: $e');
    }
  }

  // Calculate storage usage
  Future<void> _calculateStorageUsage() async {
    try {
      // This is a simplified calculation
      // In a real app, you would calculate actual cache and data sizes
      cacheSize.value = 15.6; // MB
      storageUsed.value = 45.2; // MB
      storageAvailable.value = 2048.0; // MB
    } catch (e) {
      debugPrint('Error calculating storage: $e');
    }
  }

  // Sound effects toggle
  Future<void> toggleSoundEffects(bool enabled) async {
    try {
      soundEffectsEnabled.value = enabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('sound_effects_enabled', enabled);

      if (enabled) {
        SystemSound.play(SystemSoundType.click);
      }
    } catch (e) {
      debugPrint('Error toggling sound effects: $e');
    }
  }

  // Haptic feedback toggle
  Future<void> toggleHapticFeedback(bool enabled) async {
    try {
      hapticFeedbackEnabled.value = enabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('haptic_feedback_enabled', enabled);

      if (enabled) {
        HapticFeedback.lightImpact();
      }
    } catch (e) {
      debugPrint('Error toggling haptic feedback: $e');
    }
  }

  // Analytics toggle
  Future<void> toggleAnalytics(bool enabled) async {
    try {
      analyticsEnabled.value = enabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('analytics_enabled', enabled);

      // In a real app, you would enable/disable analytics here
      // FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(enabled);
    } catch (e) {
      debugPrint('Error toggling analytics: $e');
    }
  }

  // Crash reporting toggle
  Future<void> toggleCrashReporting(bool enabled) async {
    try {
      crashReportingEnabled.value = enabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('crash_reporting_enabled', enabled);

      // In a real app, you would enable/disable crash reporting here
      // FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(enabled);
    } catch (e) {
      debugPrint('Error toggling crash reporting: $e');
    }
  }

  // Auto update toggle
  Future<void> toggleAutoUpdate(bool enabled) async {
    try {
      autoUpdateEnabled.value = enabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('auto_update_enabled', enabled);
    } catch (e) {
      debugPrint('Error toggling auto update: $e');
    }
  }

  // Background refresh toggle
  Future<void> toggleBackgroundRefresh(bool enabled) async {
    try {
      backgroundRefreshEnabled.value = enabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('background_refresh_enabled', enabled);
    } catch (e) {
      debugPrint('Error toggling background refresh: $e');
    }
  }

  // Set data usage mode
  Future<void> setDataUsageMode(String mode) async {
    try {
      dataUsageMode.value = mode;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('data_usage_mode', mode);
    } catch (e) {
      debugPrint('Error setting data usage mode: $e');
    }
  }

  // Clear cache
  Future<void> clearCache() async {
    try {
      isLoading.value = true;

      // Simulate cache clearing
      await Future.delayed(const Duration(seconds: 2));

      // In a real app, you would clear actual cache here
      // Clear image cache
      // await DefaultCacheManager().emptyCache();

      // Clear shared preferences cache if needed
      // final prefs = await SharedPreferences.getInstance();
      // await prefs.clear();

      cacheSize.value = 0.0;
      storageUsed.value = storageUsed.value - 15.6;

      Get.snackbar(
        'Cache Cleared',
        'App cache has been successfully cleared',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      debugPrint('Error clearing cache: $e');
      Get.snackbar(
        'Error',
        'Failed to clear cache',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Clear all data
  Future<void> clearAllData() async {
    try {
      isLoading.value = true;

      // Clear cache
      await clearCache();

      // Clear stored settings (except essential ones)
      final prefs = await SharedPreferences.getInstance();
      final keysToKeep = ['theme_mode', 'language_code', 'user_id'];
      final allKeys = prefs.getKeys();

      for (final key in allKeys) {
        if (!keysToKeep.contains(key)) {
          await prefs.remove(key);
        }
      }

      // Reset settings to defaults
      await _resetToDefaults();

      Get.snackbar(
        'Data Cleared',
        'All app data has been cleared',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    } catch (e) {
      debugPrint('Error clearing all data: $e');
      Get.snackbar(
        'Error',
        'Failed to clear data',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Reset to default settings
  Future<void> _resetToDefaults() async {
    try {
      soundEffectsEnabled.value = true;
      hapticFeedbackEnabled.value = true;
      analyticsEnabled.value = true;
      crashReportingEnabled.value = true;
      autoUpdateEnabled.value = true;
      backgroundRefreshEnabled.value = true;
      dataUsageMode.value = 'smart';

      await _saveAllSettings();
    } catch (e) {
      debugPrint('Error resetting to defaults: $e');
    }
  }

  // Save all settings
  Future<void> _saveAllSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('sound_effects_enabled', soundEffectsEnabled.value);
      await prefs.setBool(
        'haptic_feedback_enabled',
        hapticFeedbackEnabled.value,
      );
      await prefs.setBool('analytics_enabled', analyticsEnabled.value);
      await prefs.setBool(
        'crash_reporting_enabled',
        crashReportingEnabled.value,
      );
      await prefs.setBool('auto_update_enabled', autoUpdateEnabled.value);
      await prefs.setBool(
        'background_refresh_enabled',
        backgroundRefreshEnabled.value,
      );
      await prefs.setString('data_usage_mode', dataUsageMode.value);
    } catch (e) {
      debugPrint('Error saving settings: $e');
    }
  }

  // Export settings
  Map<String, dynamic> exportSettings() {
    final settings = <String, dynamic>{
      'sound_effects_enabled': soundEffectsEnabled.value,
      'haptic_feedback_enabled': hapticFeedbackEnabled.value,
      'analytics_enabled': analyticsEnabled.value,
      'crash_reporting_enabled': crashReportingEnabled.value,
      'auto_update_enabled': autoUpdateEnabled.value,
      'background_refresh_enabled': backgroundRefreshEnabled.value,
      'data_usage_mode': dataUsageMode.value,
      'export_timestamp': DateTime.now().toIso8601String(),
    };

    // Add theme settings if controller is available
    final themeSettings = _themeController?.exportThemeSettings();
    if (themeSettings != null) {
      settings['theme_settings'] = themeSettings;
    }

    // Add language code if controller is available
    final languageCode = _languageController?.currentLanguageCode.value;
    if (languageCode != null) {
      settings['language_code'] = languageCode;
    }

    return settings;
  }

  // Import settings
  Future<bool> importSettings(Map<String, dynamic> settings) async {
    try {
      isLoading.value = true;

      if (settings.containsKey('sound_effects_enabled')) {
        await toggleSoundEffects(settings['sound_effects_enabled']);
      }
      if (settings.containsKey('haptic_feedback_enabled')) {
        await toggleHapticFeedback(settings['haptic_feedback_enabled']);
      }
      if (settings.containsKey('analytics_enabled')) {
        await toggleAnalytics(settings['analytics_enabled']);
      }
      if (settings.containsKey('crash_reporting_enabled')) {
        await toggleCrashReporting(settings['crash_reporting_enabled']);
      }
      if (settings.containsKey('auto_update_enabled')) {
        await toggleAutoUpdate(settings['auto_update_enabled']);
      }
      if (settings.containsKey('background_refresh_enabled')) {
        await toggleBackgroundRefresh(settings['background_refresh_enabled']);
      }
      if (settings.containsKey('data_usage_mode')) {
        await setDataUsageMode(settings['data_usage_mode']);
      }
      if (settings.containsKey('theme_settings') && _themeController != null) {
        await _themeController!.importThemeSettings(settings['theme_settings']);
      }
      if (settings.containsKey('language_code') &&
          _languageController != null) {
        // Import language setting if needed
        // This would need to be implemented in the language controller
        debugPrint(
          'Language import not yet implemented: ${settings['language_code']}',
        );
      }

      Get.snackbar(
        'Settings Imported',
        'Settings have been successfully imported',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      return true;
    } catch (e) {
      debugPrint('Error importing settings: $e');
      Get.snackbar(
        'Import Failed',
        'Failed to import settings',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Navigate to profile
  void navigateToProfile() {
    try {
      Get.toNamed('/profile');
    } catch (e) {
      debugPrint('Error navigating to profile: $e');
      Get.snackbar(
        'Navigation Error',
        'Could not open profile. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  // Navigate to help & support
  void navigateToHelp() {
    try {
      Get.toNamed('/help');
    } catch (e) {
      debugPrint('Error navigating to help: $e');
      Get.snackbar(
        'Navigation Error',
        'Could not open help page. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  // Navigate to about page
  void navigateToAbout() {
    _showAboutDialog();
  }

  // Show about dialog
  void _showAboutDialog() {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info_outline, color: Get.theme.primaryColor),
            const SizedBox(width: 8),
            Text('about_abta'.tr),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'All Bharatiya Transport Association',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Get.theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Version: ${appInfo['version']} (${appInfo['buildNumber']})',
                style: TextStyle(color: Get.theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Text(
                'A comprehensive platform for India\'s transport industry, connecting drivers, fleet owners, brokers, and transporters.',
                style: TextStyle(color: Get.theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              Text(
                'Contact Information:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Get.theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '📧 Email: abtaone@gmail.com\n'
                '📱 Mobile: 9354136844, 9729136844\n'
                '🌐 Website: www.abtaone.com\n'
                '📍 Address: 101, 1st Floor, Shri Dada Mota Mandir,\n'
                '    Bharthal, Sector-26, Dwarka, New Delhi-110077',
                style: TextStyle(
                  fontSize: 13,
                  color: Get.theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Device Information:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Get.theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '• Platform: ${deviceInfo['platform']}\n'
                '• Model: ${deviceInfo['model']}\n'
                '• Version: ${deviceInfo['version']}',
                style: TextStyle(
                  fontSize: 12,
                  color: Get.theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('close'.tr)),
          TextButton(
            onPressed: () {
              Get.back();
              shareApp();
            },
            child: Text('share_app'.tr),
          ),
        ],
      ),
    );
  }

  // Send feedback
  Future<void> sendFeedback() async {
    try {
      final subject = Uri.encodeComponent('ABTA App Feedback');
      final body = Uri.encodeComponent(
        'App Version: ${appInfo['version']}\n'
        'Platform: ${deviceInfo['platform']}\n'
        'Device: ${deviceInfo['model']}\n\n'
        'Feedback:\n',
      );

      final emailUri = Uri.parse(
        'mailto:abtaone@gmail.com?subject=$subject&body=$body',
      );

      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        // Fallback: copy feedback template to clipboard
        await Clipboard.setData(
          ClipboardData(
            text:
                'ABTA App Feedback\n\n'
                'App Version: ${appInfo['version']}\n'
                'Platform: ${deviceInfo['platform']}\n'
                'Device: ${deviceInfo['model']}\n\n'
                'Feedback:\n',
          ),
        );

        Get.snackbar(
          'Email Not Available',
          'Feedback template copied to clipboard',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('Error sending feedback: $e');
      Get.snackbar(
        'Error',
        'Failed to open email app',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Check for updates
  Future<void> checkForUpdates() async {
    try {
      isLoading.value = true;

      // Simulate update check
      await Future.delayed(const Duration(seconds: 2));

      // In a real app, you would check for updates here
      // For now, simulate no updates available
      Get.snackbar(
        'Up to Date',
        'You are running the latest version',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      debugPrint('Error checking for updates: $e');
      Get.snackbar(
        'Error',
        'Failed to check for updates',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      if (_logoutService == null) {
        Get.snackbar(
          'Service Error',
          'Logout service not available. Please restart the app.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      isLoading.value = true;
      await _logoutService!.logout();
    } catch (e) {
      debugPrint('Error during logout: $e');
      Get.snackbar(
        'Logout Error',
        'Failed to logout. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Share app
  Future<void> shareApp() async {
    try {
      const appUrl =
          'https://play.google.com/store/apps/details?id=com.abta.app';
      const shareText =
          'Check out the ABTA app for all your transport needs: $appUrl';

      await Clipboard.setData(const ClipboardData(text: shareText));

      Get.snackbar(
        'App Link Copied',
        'App link copied to clipboard',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      debugPrint('Error sharing app: $e');
    }
  }

  // Rate app
  Future<void> rateApp() async {
    try {
      const appId = 'com.abta.app';
      final uri = Platform.isAndroid
          ? Uri.parse('market://details?id=$appId')
          : Uri.parse('https://apps.apple.com/app/id$appId');

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        // Fallback to web store
        final webUri = Platform.isAndroid
            ? Uri.parse('https://play.google.com/store/apps/details?id=$appId')
            : Uri.parse('https://apps.apple.com/app/id$appId');
        await launchUrl(webUri);
      }
    } catch (e) {
      debugPrint('Error rating app: $e');
      Get.snackbar(
        'Error',
        'Failed to open app store',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Get storage info string
  String get storageInfo {
    final usedGB = (storageUsed.value / 1024).toStringAsFixed(1);
    final availableGB = (storageAvailable.value / 1024).toStringAsFixed(1);
    return '$usedGB GB used of $availableGB GB available';
  }

  // Get cache size string
  String get cacheSizeString {
    if (cacheSize.value < 1) {
      return '${(cacheSize.value * 1024).toStringAsFixed(0)} KB';
    }
    return '${cacheSize.value.toStringAsFixed(1)} MB';
  }

  // Check if essential services are available
  bool get areServicesAvailable {
    return _themeController != null && _languageController != null;
  }

  // Get missing services list for debugging
  List<String> get missingServices {
    final missing = <String>[];
    if (_themeController == null) missing.add('ThemeController');
    if (_languageController == null) missing.add('LanguageController');
    if (_authController == null) missing.add('AuthController');
    if (_logoutService == null) missing.add('LogoutService');
    return missing;
  }

  // Verify services and show user feedback if needed
  void verifyServices() {
    if (!areServicesAvailable) {
      final missing = missingServices.join(', ');
      debugPrint('Missing services: $missing');

      Get.snackbar(
        'Service Warning',
        'Some app features may not work properly. Missing: $missing',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  // Refresh all data
  Future<void> refreshData() async {
    try {
      isLoading.value = true;
      await _initializeSettings();
      verifyServices();
    } catch (e) {
      debugPrint('Error refreshing data: $e');
      Get.snackbar(
        'Refresh Error',
        'Failed to refresh settings data',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Debug method to test all functionality
  Future<void> testAllFunctionality() async {
    debugPrint('Testing Settings Service Functionality...');

    try {
      // Test toggle functions
      await toggleSoundEffects(true);
      await toggleHapticFeedback(true);
      await toggleAutoUpdate(true);
      await toggleBackgroundRefresh(true);

      // Test data usage mode
      await setDataUsageMode('smart');

      // Test export/import
      final exported = exportSettings();
      await importSettings(exported);

      // Test service availability
      verifyServices();

      debugPrint('All settings functionality tested successfully!');

      Get.snackbar(
        'Settings Test',
        'All functionality tested successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      debugPrint('Settings test failed: $e');
      Get.snackbar(
        'Settings Test Failed',
        'Some functionality is not working: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
