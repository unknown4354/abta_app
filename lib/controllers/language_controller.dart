import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../services/language_support_service.dart';

class LanguageModel {
  final String name;
  final String nativeName;
  final String code;
  final Locale locale;

  LanguageModel({
    required this.name,
    required this.nativeName,
    required this.code,
    required this.locale,
  });
}

class LanguageController extends GetxController {
  static const String _prefsKey = 'language_locale';
  static const String _firstLanguageSelectionKey =
      'first_language_selection_completed';
  static const String _defaultLanguageCode = 'en_US';

  final RxString _currentLanguageCode = _defaultLanguageCode.obs;
  final RxBool _isInitialized = false.obs;
  final RxBool _isFirstTimeLanguageSelection = true.obs;

  // 10 most popular languages in India
  final List<LanguageModel> _supportedLanguages = [
    LanguageModel(
      name: 'English',
      nativeName: 'English',
      code: 'en_US',
      locale: const Locale('en', 'US'),
    ),
    LanguageModel(
      name: 'Hindi',
      nativeName: 'हिन्दी',
      code: 'hi_IN',
      locale: const Locale('hi', 'IN'),
    ),
    LanguageModel(
      name: 'Bengali',
      nativeName: 'বাংলা',
      code: 'bn_IN',
      locale: const Locale('bn', 'IN'),
    ),
    LanguageModel(
      name: 'Telugu',
      nativeName: 'తెలుగు',
      code: 'te_IN',
      locale: const Locale('te', 'IN'),
    ),
    LanguageModel(
      name: 'Marathi',
      nativeName: 'मराठी',
      code: 'mr_IN',
      locale: const Locale('mr', 'IN'),
    ),
    LanguageModel(
      name: 'Tamil',
      nativeName: 'தமிழ்',
      code: 'ta_IN',
      locale: const Locale('ta', 'IN'),
    ),
    LanguageModel(
      name: 'Gujarati',
      nativeName: 'ગુજરાતી',
      code: 'gu_IN',
      locale: const Locale('gu', 'IN'),
    ),
    LanguageModel(
      name: 'Kannada',
      nativeName: 'ಕನ್ನಡ',
      code: 'kn_IN',
      locale: const Locale('kn', 'IN'),
    ),
    LanguageModel(
      name: 'Malayalam',
      nativeName: 'മലയാളം',
      code: 'ml_IN',
      locale: const Locale('ml', 'IN'),
    ),
    LanguageModel(
      name: 'Punjabi',
      nativeName: 'ਪੰਜਾਬੀ',
      code: 'pa_IN',
      locale: const Locale('pa', 'IN'),
    ),
  ];

  // Getters
  RxString get currentLanguageCode => _currentLanguageCode;
  List<LanguageModel> get supportedLanguages => _supportedLanguages;
  RxBool get isInitialized => _isInitialized;
  RxBool get isFirstTimeLanguageSelection => _isFirstTimeLanguageSelection;

  LanguageModel get currentLanguage {
    return _supportedLanguages.firstWhere(
      (lang) => lang.code == _currentLanguageCode.value,
      orElse: () => _supportedLanguages.first,
    );
  }

  String get currentLanguageName => currentLanguage.name;
  String get currentLanguageNativeName => currentLanguage.nativeName;

  @override
  void onInit() {
    super.onInit();
    _loadSavedLanguage();
    // Initialize language support service
    try {
      Get.put(LanguageSupportService());
    } catch (e) {
      debugPrint('Language support service initialization failed: $e');
    }
  }

  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguageCode = prefs.getString(_prefsKey);
      final firstLanguageSelectionCompleted =
          prefs.getBool(_firstLanguageSelectionKey) ?? false;

      // Update first-time language selection status
      _isFirstTimeLanguageSelection.value = !firstLanguageSelectionCompleted;

      debugPrint(
          '🌐 First language selection completed: $firstLanguageSelectionCompleted');
      debugPrint(
          '🌐 Is first time selection: ${_isFirstTimeLanguageSelection.value}');

      if (savedLanguageCode != null &&
          _supportedLanguages.any((lang) => lang.code == savedLanguageCode)) {
        _currentLanguageCode.value = savedLanguageCode;
        final language = _supportedLanguages
            .firstWhere((lang) => lang.code == savedLanguageCode);

        // Update GetX locale immediately
        Get.updateLocale(language.locale);
        debugPrint(
            '🌐 Loaded saved language: ${language.nativeName} (${language.code})');
      } else {
        debugPrint('🌐 Using default language: English (en_US)');
      }

      _isInitialized.value = true;
      // Force rebuild of main app to apply language
      update();
    } catch (e) {
      debugPrint('Error loading saved language: $e');
      _isInitialized.value = true;
      _isFirstTimeLanguageSelection.value = true;
      update();
    }
  }

  Future<void> changeLanguage(String languageCode,
      {bool isFirstTimeSelection = false}) async {
    final language = _supportedLanguages.firstWhereOrNull(
      (lang) => lang.code == languageCode,
    );

    if (language == null) {
      debugPrint('Unsupported language code: $languageCode');
      _showErrorSnackbar('Unsupported language selected');
      return;
    }

    try {
      // Save to preferences first
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, languageCode);

      // If this is the first time language selection, mark it as completed
      if (isFirstTimeSelection) {
        await prefs.setBool(_firstLanguageSelectionKey, true);
        _isFirstTimeLanguageSelection.value = false;
        debugPrint('🌐 First time language selection completed');
      }

      // Update current language
      _currentLanguageCode.value = languageCode;

      // Update GetX locale immediately
      Get.updateLocale(language.locale);

      // Force rebuild of main app
      update();

      // Clear missing translations after language change
      try {
        final languageSupport = Get.find<LanguageSupportService>();
        languageSupport.clearMissingTranslations();
      } catch (e) {
        debugPrint('Language support service not available: $e');
      }

      debugPrint(
          '🌐 Language changed to: ${language.nativeName} (${language.code})');

      // Show success message in new language (only if not first time selection)
      if (!isFirstTimeSelection) {
        Future.delayed(const Duration(milliseconds: 100), () {
          _showSuccessSnackbar(
            'language_changed'.tr,
            'language_updated_to'.trParams({'language': language.nativeName}),
          );
        });
      }
    } catch (e) {
      debugPrint('Error changing language: $e');
      _showErrorSnackbar('Failed to change language. Please try again.');
    }
  }

  Future<void> changeLanguageByModel(LanguageModel language,
      {bool isFirstTimeSelection = false}) async {
    await changeLanguage(language.code,
        isFirstTimeSelection: isFirstTimeSelection);
  }

  /// Check if the user has completed first-time language selection
  bool hasCompletedFirstTimeLanguageSelection() {
    return !_isFirstTimeLanguageSelection.value;
  }

  /// Reset first-time language selection (for testing purposes)
  Future<void> resetFirstTimeLanguageSelection() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_firstLanguageSelectionKey, false);
      _isFirstTimeLanguageSelection.value = true;
      debugPrint('🌐 First time language selection reset');
    } catch (e) {
      debugPrint('Error resetting first time language selection: $e');
    }
  }

  void _showSuccessSnackbar(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.green.withOpacity(0.1),
      colorText: Colors.green.shade700,
      icon: const Icon(Icons.check_circle, color: Colors.green),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
    );
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      backgroundColor: Colors.red.withOpacity(0.1),
      colorText: Colors.red.shade700,
      icon: const Icon(Icons.error, color: Colors.red),
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
    );
  }

  /// Get language support status for debugging
  void printLanguageSupportStatus() {
    try {
      final languageSupport = Get.find<LanguageSupportService>();
      languageSupport.printLanguageSupportStatus();
    } catch (e) {
      debugPrint('Language support service not available: $e');
    }
  }

  /// Check if current language is fully supported
  bool isCurrentLanguageFullySupported() {
    try {
      final languageSupport = Get.find<LanguageSupportService>();
      return languageSupport.missingTranslations.isEmpty;
    } catch (e) {
      debugPrint('Language support service not available: $e');
      return true; // Assume supported if service unavailable
    }
  }

  /// Get translation completeness percentage
  double getTranslationCompleteness() {
    try {
      final languageSupport = Get.find<LanguageSupportService>();
      final currentTranslations =
          Get.translations[_currentLanguageCode.value] ?? {};
      return languageSupport
          .getTranslationCompleteness(currentTranslations.keys.toList());
    } catch (e) {
      debugPrint('Language support service not available: $e');
      return 100.0; // Assume complete if service unavailable
    }
  }

  /// Helper method to check if a language is RTL
  bool isRTL(String languageCode) {
    // None of the supported Indian languages are RTL
    // But this can be extended if Arabic, Urdu, etc. are added
    const rtlLanguages = ['ar', 'he', 'fa', 'ur'];
    final langPrefix = languageCode.split('_')[0];
    return rtlLanguages.contains(langPrefix);
  }
}
