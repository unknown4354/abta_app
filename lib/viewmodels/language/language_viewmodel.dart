import 'package:get/get.dart';
import '../../controllers/language_controller.dart';

class LanguageViewModel extends GetxController {
  final RxString _selectedLanguage = ''.obs;
  final List<String> _languages = [];
  bool _isInitialized = false;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final languageController = Get.find<LanguageController>();
      _selectedLanguage.value = languageController.currentLanguage.value;
      _languages.addAll(languageController.supportedLanguages);
      _isInitialized = true;
    } catch (e) {
      print('Error initializing LanguageViewModel: $e');
    }
  }

  // Getters
  List<String> get languages => _languages;
  RxString get selectedLanguage => _selectedLanguage;

  void selectLanguage(String lang) {
    if (!_isInitialized) return;

    try {
      final languageController = Get.find<LanguageController>();
      languageController.changeLanguage(lang);
      _selectedLanguage.value = lang;
    } catch (e) {
      print('Error selecting language: $e');
    }
  }

  Future<void> onContinue() async {
    if (!_isInitialized) {
      Get.snackbar('Error', 'Please wait while the app initializes');
      return;
    }

    if (_selectedLanguage.value.isNotEmpty) {
      // Navigate to login screen
      Get.offAllNamed('/login');
    } else {
      Get.snackbar('Error', 'Please select a language');
    }
  }
}
