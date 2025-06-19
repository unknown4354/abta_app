import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../controllers/theme_controller.dart';
import '../controllers/auth_controller_firebase.dart';
import '../services/navigation_service.dart';

class SettingsViewModel extends GetxController {
  final ThemeController _themeController = Get.find<ThemeController>();
  final AuthControllerFirebase _authController =
      Get.find<AuthControllerFirebase>();
  final NavigationService _navigationService = Get.find<NavigationService>();

  // Reactive variables
  final RxBool isLoading = false.obs;

  // Getters for theme
  ThemeMode get themeMode => _themeController.themeMode;
  bool get isDarkMode => _themeController.themeMode == ThemeMode.dark;

  // Toggle theme
  void toggleTheme() {
    _themeController.toggleTheme();
  }

  // Change language
  void changeLanguage() {
    _navigationService.toLanguage();
  }

  // Logout
  Future<void> logout() async {
    isLoading.value = true;
    try {
      await _authController.logout();
      // Navigation is handled in the auth controller
    } catch (e) {
      // Error handling is done in auth controller
    } finally {
      isLoading.value = false;
    }
  }

  // Help & Support
  void navigateToHelp() {
    _navigationService.toHelp();
  }

  // Navigate to profile
  void navigateToProfile() {
    _navigationService.toProfile();
  }

  // Go back
  void goBack() {
    _navigationService.goBack();
  }
}
