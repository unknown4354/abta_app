import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../views/otp/otp_verification_view.dart';

class OTPViewModel extends GetxController {
  final phoneController = TextEditingController();

  // ValueNotifier for state management
  final phoneValidationNotifier = ValueNotifier<bool>(false);
  final loadingNotifier = ValueNotifier<bool>(false);

  // Keep the RxVars for compatibility with other parts of the app
  var isPhoneValid = false.obs;
  var isLoading = false.obs;

  OTPViewModel() {
    phoneController.addListener(validatePhone);
  }

  void validatePhone() {
    final phone = phoneController.text.trim();
    // Check if it's a valid 10-digit number and starts with 6-9
    final valid = phone.length == 10 &&
        int.tryParse(phone) != null &&
        int.parse(phone[0]) >= 6;

    phoneValidationNotifier.value = valid;
    isPhoneValid.value = valid;
  }

  void onContinue() async {
    if (phoneValidationNotifier.value) {
      try {
        loadingNotifier.value = true;
        isLoading.value = true;

        // Simulate API call
        await Future.delayed(const Duration(seconds: 1));

        // Proceed to OTP verification
        Get.to(() => const OTPVerificationView(), arguments: {
          'phoneNumber': phoneController.text.trim(),
        });
      } finally {
        loadingNotifier.value = false;
        isLoading.value = false;
      }
    } else {
      Get.snackbar(
        'Error',
        'Please enter a valid 10-digit phone number',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    }
  }

  @override
  void onClose() {
    phoneController.dispose();
    phoneValidationNotifier.dispose();
    loadingNotifier.dispose();
    super.onClose();
  }
}
