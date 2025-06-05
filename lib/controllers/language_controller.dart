import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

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
  static const String _defaultLanguageCode = 'en_US';

  final RxString _currentLanguageCode = _defaultLanguageCode.obs;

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
  }

  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguageCode = prefs.getString(_prefsKey);
      if (savedLanguageCode != null &&
          _supportedLanguages.any((lang) => lang.code == savedLanguageCode)) {
        _currentLanguageCode.value = savedLanguageCode;
        final language = _supportedLanguages
            .firstWhere((lang) => lang.code == savedLanguageCode);
        Get.updateLocale(language.locale);
      }
    } catch (e) {
      debugPrint('Error loading saved language: $e');
    }
  }

  Future<void> changeLanguage(String languageCode) async {
    final language = _supportedLanguages.firstWhereOrNull(
      (lang) => lang.code == languageCode,
    );

    if (language == null) {
      debugPrint('Unsupported language code: $languageCode');
      Get.snackbar(
        'Error',
        'Unsupported language selected',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, languageCode);
      _currentLanguageCode.value = languageCode;

      // Update app locale
      Get.updateLocale(language.locale);

      // Show success message
      Get.snackbar(
        'language_changed'.tr,
        'language_updated_to'.trParams({'language': language.nativeName}),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      debugPrint('Error changing language: $e');
      Get.snackbar(
        'Error',
        'Failed to change language. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> changeLanguageByModel(LanguageModel language) async {
    await changeLanguage(language.code);
  }
}
