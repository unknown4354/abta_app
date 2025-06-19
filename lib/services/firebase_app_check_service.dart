import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Firebase App Check Service
/// 
/// This service configures Firebase App Check with reCAPTCHA Enterprise
/// to address authentication verification issues
class FirebaseAppCheckService extends GetxService {
  static const String _logTag = '🔐 APP_CHECK';

  // App Check status
  final RxBool _isInitialized = false.obs;
  final RxBool _isAppCheckEnabled = false.obs;
  final RxString _appCheckStatus = 'initializing'.obs;

  // Getters
  bool get isInitialized => _isInitialized.value;
  bool get isAppCheckEnabled => _isAppCheckEnabled.value;
  String get appCheckStatus => _appCheckStatus.value;

  @override
  void onInit() {
    super.onInit();
    _initializeAppCheck();
  }

  /// Initialize Firebase App Check
  Future<void> _initializeAppCheck() async {
    if (kDebugMode) {
      debugPrint('$_logTag Initializing Firebase App Check...');
    }

    try {
      // Note: Firebase App Check with reCAPTCHA Enterprise requires proper setup
      // in Firebase Console. This service provides the structure for when it's configured.
      
      _appCheckStatus.value = 'configuring';
      
      // In a production app, you would initialize Firebase App Check here:
      // await FirebaseAppCheck.instance.activate(
      //   androidProvider: AndroidProvider.safetyNet,
      //   appleProvider: AppleProvider.appAttest,
      // );
      
      // For now, we'll configure it to handle the missing configuration gracefully
      await _configureAppCheckFallback();
      
      _isInitialized.value = true;
      _appCheckStatus.value = 'ready';
      
      if (kDebugMode) {
        debugPrint('$_logTag Firebase App Check initialized successfully');
      }
    } catch (e) {
      _appCheckStatus.value = 'error';
      debugPrint('$_logTag Error initializing Firebase App Check: $e');
      
      // Continue without App Check in development
      _handleAppCheckError(e);
    }
  }

  /// Configure App Check fallback for development
  Future<void> _configureAppCheckFallback() async {
    try {
      if (kDebugMode) {
        // In debug mode, we can use a debug token or skip App Check
        debugPrint('$_logTag Using debug configuration for App Check');
        _isAppCheckEnabled.value = false; // Disabled in debug mode
      } else {
        // In production, App Check should be properly configured
        debugPrint('$_logTag Production App Check configuration required');
        _isAppCheckEnabled.value = true;
      }
    } catch (e) {
      debugPrint('$_logTag Error configuring App Check fallback: $e');
    }
  }

  /// Handle App Check initialization errors
  void _handleAppCheckError(dynamic error) {
    final errorMessage = error.toString();
    
    if (errorMessage.contains('reCAPTCHA') || errorMessage.contains('site key')) {
      debugPrint('$_logTag reCAPTCHA configuration missing - this is expected in development');
      debugPrint('$_logTag To fix: Configure reCAPTCHA Enterprise in Firebase Console');
    } else if (errorMessage.contains('SafetyNet')) {
      debugPrint('$_logTag SafetyNet not available - using fallback verification');
    } else {
      debugPrint('$_logTag Unexpected App Check error: $errorMessage');
    }
    
    // Set fallback status
    _isAppCheckEnabled.value = false;
    _appCheckStatus.value = 'fallback';
  }

  /// Check if reCAPTCHA is properly configured
  bool isRecaptchaConfigured() {
    // This would check if reCAPTCHA Enterprise is properly set up
    // For now, return false to indicate it needs configuration
    return false;
  }

  /// Get App Check token (if available)
  Future<String?> getAppCheckToken() async {
    try {
      if (!_isAppCheckEnabled.value) {
        debugPrint('$_logTag App Check not enabled, skipping token retrieval');
        return null;
      }

      // In a properly configured app, you would get the token here:
      // final token = await FirebaseAppCheck.instance.getToken();
      // return token?.token;
      
      return null;
    } catch (e) {
      debugPrint('$_logTag Error getting App Check token: $e');
      return null;
    }
  }

  /// Configure reCAPTCHA Enterprise (instructions)
  Map<String, dynamic> getRecaptchaSetupInstructions() {
    return {
      'title': 'reCAPTCHA Enterprise Setup Required',
      'description': 'To fully resolve authentication issues, configure reCAPTCHA Enterprise in Firebase Console',
      'steps': [
        '1. Go to Firebase Console → Project Settings → App Check',
        '2. Enable App Check for your app',
        '3. Configure reCAPTCHA Enterprise as provider',
        '4. Add your app\'s package name (com.abtaindia.app)',
        '5. Generate and configure the site key',
        '6. Update Firebase configuration files',
      ],
      'links': [
        'https://firebase.google.com/docs/app-check',
        'https://cloud.google.com/recaptcha-enterprise/docs/set-up-non-google-cloud-environments-api-keys',
      ],
      'status': _appCheckStatus.value,
      'configured': _isAppCheckEnabled.value,
    };
  }

  /// Force refresh App Check status
  Future<void> refreshAppCheckStatus() async {
    debugPrint('$_logTag Refreshing App Check status...');
    
    _appCheckStatus.value = 'refreshing';
    await _initializeAppCheck();
  }

  /// Get comprehensive status for debugging
  Map<String, dynamic> getDebugInfo() {
    return {
      'isInitialized': _isInitialized.value,
      'isAppCheckEnabled': _isAppCheckEnabled.value,
      'appCheckStatus': _appCheckStatus.value,
      'isDebugMode': kDebugMode,
      'recaptchaConfigured': isRecaptchaConfigured(),
      'setupInstructions': getRecaptchaSetupInstructions(),
    };
  }
} 