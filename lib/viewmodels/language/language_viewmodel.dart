import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import '../../controllers/language_controller.dart';
import '../../routes/app_routes.dart';

class LanguageViewModel extends GetxController {
  final RxString _selectedLanguageCode = ''.obs;
  final RxBool _isFirstTimeSelection = false.obs;
  final RxList<LanguageModel> _languages = <LanguageModel>[].obs;
  final RxBool _isInitialized = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final languageController = Get.find<LanguageController>();
      _selectedLanguageCode.value =
          languageController.currentLanguageCode.value;
      _languages.addAll(languageController.supportedLanguages);

      // Check if this is first-time language selection
      _isFirstTimeSelection.value =
          languageController.isFirstTimeLanguageSelection.value;

      _isInitialized.value = true;
      update();
    } catch (e) {
      debugPrint('Error initializing LanguageViewModel: $e');
      _isInitialized.value =
          true; // Set as initialized even if there's an error
    }
  }

  // Getters
  RxList<LanguageModel> get languages => _languages;
  RxString get selectedLanguageCode => _selectedLanguageCode;
  RxBool get isFirstTimeSelection => _isFirstTimeSelection;

  // Setters
  void setFirstTimeSelection(bool isFirstTime) {
    _isFirstTimeSelection.value = isFirstTime;
    update();
  }

  LanguageModel? get selectedLanguage {
    return _languages.firstWhereOrNull(
      (lang) => lang.code == _selectedLanguageCode.value,
    );
  }

  void selectLanguage(String languageCode) {
    if (!_isInitialized.value) return;

    try {
      final language =
          _languages.firstWhereOrNull((lang) => lang.code == languageCode);
      if (language != null) {
        _selectedLanguageCode.value = languageCode;

        // Don't immediately apply language change for first-time selection
        // Let user confirm their choice first
        if (!_isFirstTimeSelection.value) {
          final languageController = Get.find<LanguageController>();
          languageController.changeLanguage(languageCode);
        }
      }
    } catch (e) {
      debugPrint('Error selecting language: $e');
    }
  }

  void selectLanguageByModel(LanguageModel language) {
    selectLanguage(language.code);
  }

  Future<void> onContinue() async {
    if (!_isInitialized.value) {
      Get.snackbar('error'.tr, 'please_wait_app_initializing'.tr);
      return;
    }

    if (_selectedLanguageCode.value.isEmpty) {
      Get.snackbar('error'.tr, 'please_select_language'.tr);
      return;
    }

    try {
      final languageController = Get.find<LanguageController>();

      // Apply the selected language
      await languageController.changeLanguage(
        _selectedLanguageCode.value,
        isFirstTimeSelection: _isFirstTimeSelection.value,
      );

      // Navigate based on whether this is first-time selection
      if (_isFirstTimeSelection.value) {
        // First time setup - go to login/onboarding flow
        Get.offAllNamed(AppRoutes.LOGIN);
      } else {
        // Regular language change - go back to previous screen
        Get.back();
      }
    } catch (e) {
      debugPrint('Error in onContinue: $e');
      Get.snackbar('error'.tr, 'something_went_wrong'.tr);
    }
  }

  /// Get welcome message based on first-time selection status
  String getWelcomeMessage() {
    if (_isFirstTimeSelection.value) {
      return 'welcome_to_abta'.tr;
    } else {
      return 'language_preference'.tr;
    }
  }

  /// Get subtitle message based on first-time selection status
  String getSubtitleMessage() {
    if (_isFirstTimeSelection.value) {
      return 'select_your_preferred_language_to_get_started'.tr;
    } else {
      return 'choose_your_language'.tr;
    }
  }

  /// Get continue button text based on context
  String getContinueButtonText() {
    if (_isFirstTimeSelection.value) {
      return 'get_started'.tr;
    } else {
      return 'apply_language'.tr;
    }
  }
}
