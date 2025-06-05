import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import '../../controllers/language_controller.dart';

class LanguageViewModel extends GetxController {
  final RxString _selectedLanguageCode = ''.obs;
  final List<LanguageModel> _languages = [];
  bool _isInitialized = false;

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
      _isInitialized = true;
    } catch (e) {
      debugPrint('Error initializing LanguageViewModel: $e');
    }
  }

  // Getters
  List<LanguageModel> get languages => _languages;
  RxString get selectedLanguageCode => _selectedLanguageCode;

  LanguageModel? get selectedLanguage {
    return _languages.firstWhereOrNull(
      (lang) => lang.code == _selectedLanguageCode.value,
    );
  }

  void selectLanguage(String languageCode) {
    if (!_isInitialized) return;

    try {
      final language =
          _languages.firstWhereOrNull((lang) => lang.code == languageCode);
      if (language != null) {
        final languageController = Get.find<LanguageController>();
        languageController.changeLanguage(languageCode);
        _selectedLanguageCode.value = languageCode;
      }
    } catch (e) {
      debugPrint('Error selecting language: $e');
    }
  }

  void selectLanguageByModel(LanguageModel language) {
    selectLanguage(language.code);
  }

  Future<void> onContinue() async {
    if (!_isInitialized) {
      Get.snackbar('error'.tr, 'please_wait_app_initializing'.tr);
      return;
    }

    if (_selectedLanguageCode.value.isNotEmpty) {
      // Navigate to login screen
      Get.offAllNamed('/login');
    } else {
      Get.snackbar('error'.tr, 'please_select_language'.tr);
    }
  }
}
