import 'package:get/get.dart';
import 'dart:async';
import '../services/firebase_service.dart';
import '../services/navigation_service.dart';
import '../routes/app_routes.dart';
import 'package:flutter/foundation.dart';

class SplashViewModel extends GetxController {
  final NavigationService _navigationService = Get.find<NavigationService>();
  final RxBool isInitialized = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  void _initialize() async {
    // Delay for splash screen animation (if any)
    await Future.delayed(const Duration(seconds: 2));

    // Check if language is selected
    final bool languageSelected = await _checkLanguageSelected();

    if (!languageSelected) {
      _navigationService.navigateToAndClearStack(AppRoutes.LANGUAGE);
      return;
    }

    // Check authentication status
    try {
      final FirebaseService firebaseService = Get.find<FirebaseService>();

      // Navigate based on auth status
      if (firebaseService.user.value != null) {
        _navigationService.navigateToAndClearStack(AppRoutes.HOME);
      } else {
        _navigationService.navigateToAndClearStack(AppRoutes.LOGIN);
      }
    } catch (e) {
      // If there's an error, go to login
      _navigationService.navigateToAndClearStack(AppRoutes.LOGIN);
    }
  }

  Future<bool> _checkLanguageSelected() async {
    // Implementation depends on how you store language preferences
    // For example, using SharedPreferences
    return true; // Placeholder - replace with actual implementation
  }
}
