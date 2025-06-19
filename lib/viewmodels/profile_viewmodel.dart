import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller_firebase.dart';
import '../services/navigation_service.dart';

class ProfileViewModel extends GetxController {
  final AuthControllerFirebase _authController =
      Get.find<AuthControllerFirebase>();
  final NavigationService _navigationService = Get.find<NavigationService>();

  // Form controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  // Form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Reactive variables
  final RxBool isLoading = false.obs;
  final RxMap<String, dynamic> userData = RxMap<String, dynamic>({});

  @override
  void onInit() {
    super.onInit();
    _loadProfile();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  void _loadProfile() {
    userData.value = _authController.userData;

    // Populate text controllers
    nameController.text = userData['name'] ?? '';
    emailController.text = userData['email'] ?? '';
    phoneController.text = userData['phone'] ?? '';
  }

  // Validation methods
  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    if (!GetUtils.isEmail(value)) {
      return 'Enter a valid email';
    }

    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    // Add additional validation as needed
    return null;
  }

  // Update profile information
  Future<void> updateProfile() async {
    if (!formKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      // Gather updated data
      final updatedData = {
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
      };

      // Here you would call the service to update the profile
      // For example: await _profileService.updateProfile(updatedData);

      // Update local user data
      userData.value = {...userData, ...updatedData};

      // Notify listeners and show success message
      update();
      NavigationService.to.showSnackBar(
        message: 'Profile updated successfully',
        type: SnackBarType.success,
      );
    } catch (e) {
      debugPrint('Error updating profile: $e');
      _navigationService.showSnackBar(
        message: 'Failed to update profile',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Go back
  void goBack() {
    _navigationService.goBack();
  }
}
