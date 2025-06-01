import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class LanguageController extends GetxController {
  static const String _prefsKey = 'language';
  static const String _defaultLanguage = 'English';

  final RxString _currentLanguage = _defaultLanguage.obs;
  final List<String> _supportedLanguages = [
    'English',
    'Hindi',
    'Bengali',
    'Telugu',
    'Marathi',
    'Tamil',
    'Gujarati',
    'Kannada',
    'Malayalam',
    'Punjabi',
  ];

  // Getters
  RxString get currentLanguage => _currentLanguage;
  List<String> get supportedLanguages => _supportedLanguages;

  @override
  void onInit() {
    super.onInit();
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguage = prefs.getString(_prefsKey);
      if (savedLanguage != null &&
          _supportedLanguages.contains(savedLanguage)) {
        _currentLanguage.value = savedLanguage;
      }
    } catch (e) {
      print('Error loading saved language: $e');
    }
  }

  Future<void> changeLanguage(String language) async {
    if (!_supportedLanguages.contains(language)) {
      print('Unsupported language: $language');
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, language);
      _currentLanguage.value = language;

      // Update app locale
      final locale = _getLocaleForLanguage(language);
      Get.updateLocale(locale);
    } catch (e) {
      print('Error changing language: $e');
    }
  }

  Locale _getLocaleForLanguage(String language) {
    switch (language) {
      case 'Hindi':
        return const Locale('hi', 'IN');
      case 'Bengali':
        return const Locale('bn', 'IN');
      case 'Telugu':
        return const Locale('te', 'IN');
      case 'Marathi':
        return const Locale('mr', 'IN');
      case 'Tamil':
        return const Locale('ta', 'IN');
      case 'Gujarati':
        return const Locale('gu', 'IN');
      case 'Kannada':
        return const Locale('kn', 'IN');
      case 'Malayalam':
        return const Locale('ml', 'IN');
      case 'Punjabi':
        return const Locale('pa', 'IN');
      default:
        return const Locale('en', 'US');
    }
  }
}
