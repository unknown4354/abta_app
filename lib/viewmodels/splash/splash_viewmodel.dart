import 'package:get/get.dart';
import 'dart:async';
import '../../views/language/language_view.dart';

class SplashViewModel extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _navigateToLanguage();
  }

  void _navigateToLanguage() async {
    await Future.delayed(const Duration(seconds: 2));
    Get.offAll(() => LanguageView());
  }
}
