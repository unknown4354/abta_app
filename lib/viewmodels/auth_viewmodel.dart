import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../services/navigation_service.dart';

class AuthViewModel extends GetxController {
  final AuthController _authController = Get.find<AuthController>();
  final NavigationService _navigationService = Get.find<NavigationService>();

  // Form controllers
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  // Form keys
  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> otpFormKey = GlobalKey<FormState>();

  // Reactive variables
  final RxBool isLoading = false.obs;
  final RxBool otpSent = false.obs;
  final RxString phoneNumber = ''.obs;

  @override
  void onClose() {
    phoneController.dispose();
    otpController.dispose();
    super.onClose();
  }

  // Validate phone number
  String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    // Add additional phone validation as needed
    return null;
  }

  // Validate OTP code
  String? validateOTP(String? value) {
    if (value == null || value.isEmpty) {
      return 'OTP code is required';
    }

    if (value.length < 6) {
      return 'OTP code must be 6 digits';
    }

    return null;
  }

  // Send OTP to phone number
  Future<void> sendOTP() async {
    if (!loginFormKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      phoneNumber.value = phoneController.text;
      await _authController.requestPhoneVerification(phoneNumber.value);
      otpSent.value = true;
      _navigationService.toOTP();
    } catch (e) {
      // Error handling is done in AuthController
    } finally {
      isLoading.value = false;
    }
  }

  // Verify OTP code
  Future<void> verifyOTP() async {
    if (!otpFormKey.currentState!.validate()) return;

    isLoading.value = true;
    try {
      await _authController.verifyPhoneCode(otpController.text);
      // Navigation handled in AuthController based on user status
    } catch (e) {
      // Error handling is done in AuthController
    } finally {
      isLoading.value = false;
    }
  }

}
