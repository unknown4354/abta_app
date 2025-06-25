import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../lib/controllers/language_controller.dart';
import '../lib/viewmodels/language/language_viewmodel.dart';
import '../lib/config/translations.dart';

void main() {
  group('First-Time Language Selection Tests', () {
    late LanguageController languageController;
    late LanguageViewModel languageViewModel;

    setUp(() async {
      // Reset GetX and enable test mode
      Get.reset();
      Get.testMode = true;

      // Mock SharedPreferences
      SharedPreferences.setMockInitialValues({});

      // Set up translations
      Get.addTranslations(AppTranslations().keys);

      // Initialize controllers
      languageController = LanguageController();
      Get.put(languageController);

      languageViewModel = LanguageViewModel();
      Get.put(languageViewModel);

      // Wait for initialization
      await Future.delayed(const Duration(milliseconds: 100));
    });

    tearDown(() {
      Get.reset();
      Get.testMode = false;
    });

    test('Language controller should detect first-time language selection',
        () async {
      // Fresh installation should require first-time language selection
      expect(languageController.isFirstTimeLanguageSelection.value, true);
      expect(
          languageController.hasCompletedFirstTimeLanguageSelection(), false);
    });

    test('Language controller should track completion of first-time selection',
        () async {
      // Initially should be first time
      expect(languageController.isFirstTimeLanguageSelection.value, true);

      // Change language with first-time flag
      await languageController.changeLanguage('hi_IN',
          isFirstTimeSelection: true);

      // Should no longer be first time
      expect(languageController.isFirstTimeLanguageSelection.value, false);
      expect(languageController.hasCompletedFirstTimeLanguageSelection(), true);
    });

    test(
        'Language view model should properly handle first-time selection state',
        () async {
      // Wait for view model to initialize
      await Future.delayed(const Duration(milliseconds: 200));

      // Should detect first-time selection
      expect(languageViewModel.isFirstTimeSelection.value, true);

      // Should provide appropriate welcome messages (check for translation key or actual text)
      final welcomeMessage = languageViewModel.getWelcomeMessage();
      expect(
          welcomeMessage.contains('Welcome') ||
              welcomeMessage.contains('welcome_to_abta'),
          true);

      final continueButtonText = languageViewModel.getContinueButtonText();
      expect(
          continueButtonText.contains('GET STARTED') ||
              continueButtonText.contains('get_started'),
          true);
    });

    test(
        'Language selection should not immediately apply during first-time selection',
        () async {
      // Wait for initialization
      await Future.delayed(const Duration(milliseconds: 200));

      final initialLanguage = languageController.currentLanguageCode.value;

      // Select a different language
      languageViewModel.selectLanguage('hi_IN');

      // Language should not change immediately for first-time selection
      expect(languageController.currentLanguageCode.value,
          equals(initialLanguage));
      expect(languageViewModel.selectedLanguageCode.value, equals('hi_IN'));
    });

    test('Reset first-time selection should work for testing', () async {
      // Complete first-time selection
      await languageController.changeLanguage('hi_IN',
          isFirstTimeSelection: true);
      expect(languageController.isFirstTimeLanguageSelection.value, false);

      // Reset for testing
      await languageController.resetFirstTimeLanguageSelection();
      expect(languageController.isFirstTimeLanguageSelection.value, true);
    });

    test('All supported languages should be available', () {
      final supportedLanguages = languageController.supportedLanguages;

      // Should have 10 Indian languages
      expect(supportedLanguages.length, equals(10));

      // Should include English and Hindi
      expect(supportedLanguages.any((lang) => lang.code == 'en_US'), true);
      expect(supportedLanguages.any((lang) => lang.code == 'hi_IN'), true);

      // Should have native names
      final hindiLanguage =
          supportedLanguages.firstWhere((lang) => lang.code == 'hi_IN');
      expect(hindiLanguage.nativeName, equals('हिन्दी'));
    });

    test(
        'Language selection view model should provide context-appropriate messages',
        () async {
      // Wait for initialization
      await Future.delayed(const Duration(milliseconds: 200));

      // For first-time selection
      expect(languageViewModel.isFirstTimeSelection.value, true);

      // Check welcome message (could be translation key or actual text)
      final welcomeMessage = languageViewModel.getWelcomeMessage();
      expect(welcomeMessage.isNotEmpty, true);

      // Check subtitle message
      final subtitleMessage = languageViewModel.getSubtitleMessage();
      expect(subtitleMessage.isNotEmpty, true);

      // Check continue button text
      final continueButtonText = languageViewModel.getContinueButtonText();
      expect(continueButtonText.isNotEmpty, true);
    });

    test('Language change should work properly', () async {
      // Wait for initialization
      await Future.delayed(const Duration(milliseconds: 200));

      // Select a language
      languageViewModel.selectLanguage('hi_IN');
      expect(languageViewModel.selectedLanguageCode.value, equals('hi_IN'));

      // Apply the language change directly
      await languageController.changeLanguage('hi_IN',
          isFirstTimeSelection: true);

      // Language should now be applied
      expect(languageController.currentLanguageCode.value, equals('hi_IN'));
      expect(languageController.isFirstTimeLanguageSelection.value, false);
    });
  });

  group('Language Persistence Tests', () {
    setUp(() {
      Get.testMode = true;
    });

    tearDown(() {
      Get.reset();
      Get.testMode = false;
    });

    test('Language preference should persist across app restarts', () async {
      // Reset GetX
      Get.reset();
      Get.testMode = true;

      // Set up SharedPreferences with saved language
      SharedPreferences.setMockInitialValues({
        'language_locale': 'hi_IN',
        'first_language_selection_completed': true,
      });

      // Set up translations
      Get.addTranslations(AppTranslations().keys);

      // Initialize controller
      final languageController = LanguageController();
      Get.put(languageController);

      // Wait for initialization
      await Future.delayed(const Duration(milliseconds: 100));

      // Should load saved language and not require first-time selection
      expect(languageController.currentLanguageCode.value, equals('hi_IN'));
      expect(languageController.isFirstTimeLanguageSelection.value, false);
    });

    test('Fresh install should require first-time language selection',
        () async {
      // Reset GetX
      Get.reset();
      Get.testMode = true;

      // Set up empty SharedPreferences (fresh install)
      SharedPreferences.setMockInitialValues({});

      // Set up translations
      Get.addTranslations(AppTranslations().keys);

      // Initialize controller
      final languageController = LanguageController();
      Get.put(languageController);

      // Wait for initialization
      await Future.delayed(const Duration(milliseconds: 100));

      // Should require first-time selection with default language
      expect(languageController.currentLanguageCode.value, equals('en_US'));
      expect(languageController.isFirstTimeLanguageSelection.value, true);
    });
  });
}
