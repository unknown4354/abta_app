import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import '../../services/firebase_service.dart';
import '../../routes/app_routes.dart';

class OTPVerificationViewModel extends GetxController {
  final List<TextEditingController> otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> focusNodes = List.generate(6, (_) => FocusNode());

  var remainingTime = 60.obs;
  var canResendOtp = false.obs;
  var isVerifying = false.obs;
  var isOtpComplete = false.obs;
  var errorMessage = ''.obs;

  Timer? _timer;
  final FirebaseService _firebaseService = Get.find<FirebaseService>();
  final String? verificationId = Get.arguments?['verificationId'];
  final String? phoneNumber = Get.arguments?['phoneNumber'];

  @override
  void onInit() {
    super.onInit();
    _startTimer();
    // Set up focus node listeners
    for (int i = 0; i < 6; i++) {
      focusNodes[i].addListener(() {
        if (isClosed) return; // Check if controller is closed
        if (focusNodes[i].hasFocus) {
          // Select all text when focused
          otpControllers[i].selection = TextSelection(
            baseOffset: 0,
            extentOffset: otpControllers[i].text.length,
          );
        }
        update();
      });
    }
  }

  void _startTimer() {
    if (isClosed) return; // Check if controller is closed

    remainingTime.value = 60;
    canResendOtp.value = false;
    update();

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      if (remainingTime.value > 0) {
        remainingTime.value--;
        update();
      } else {
        canResendOtp.value = true;
        update();
        timer.cancel();
      }
    });
  }

  void onOtpChanged(int index, String value) {
    if (isClosed) return; // Check if controller is closed

    if (value.length > 1) {
      // Handle pasted OTP
      final otp = value.replaceAll(RegExp(r'[^0-9]'), '');
      if (otp.length == 6) {
        for (int i = 0; i < 6; i++) {
          otpControllers[i].text = otp[i];
        }
        focusNodes[5].requestFocus();
        isOtpComplete.value = true;
        update();
        return;
      }
    }

    if (value.isNotEmpty) {
      if (index < 5) {
        focusNodes[index + 1].requestFocus();
      } else {
        focusNodes[index].unfocus();
      }
    } else if (value.isEmpty && index > 0) {
      focusNodes[index - 1].requestFocus();
    }

    // Check if all fields are filled
    isOtpComplete.value = otpControllers.every((c) => c.text.isNotEmpty);
    update();
  }

  Future<void> onVerify() async {
    if (isClosed) return; // Check if controller is closed
    if (isVerifying.value) return;
    if (verificationId == null) {
      errorMessage.value = 'Verification ID not found';
      return;
    }

    isVerifying.value = true;
    errorMessage.value = '';
    update();

    final enteredOtp = otpControllers.map((c) => c.text).join();

    if (enteredOtp.length != 6) {
      errorMessage.value = 'Please enter a complete 6-digit OTP';
      isVerifying.value = false;
      update();
      return;
    }

    try {
      // Verify OTP using Firebase service
      await _firebaseService.verifyOTP(enteredOtp);

      // Check if user is authenticated
      if (_firebaseService.user.value != null) {
        // Clear OTP controllers
        for (var controller in otpControllers) {
          controller.clear();
        }

        // Navigate to home
        Get.offAllNamed(Routes.HOME);
      } else {
        errorMessage.value = 'Failed to authenticate. No user returned.';
      }
    } catch (e) {
      errorMessage.value = 'Invalid OTP. Please try again';
      print('Error verifying OTP: $e');
    } finally {
      isVerifying.value = false;
      update();
    }
  }

  Future<void> resendOtp() async {
    if (isClosed) return; // Check if controller is closed
    if (!canResendOtp.value || phoneNumber == null) return;

    try {
      isVerifying.value = true;
      errorMessage.value = '';
      update();

      // Clear all fields
      for (var controller in otpControllers) {
        controller.clear();
      }
      focusNodes[0].requestFocus();

      // Resend OTP using Firebase service
      await _firebaseService.sendOTP(phoneNumber!);
      _startTimer();
    } catch (e) {
      errorMessage.value = 'Failed to resend OTP';
      print('Error resending OTP: $e');
    } finally {
      isVerifying.value = false;
      update();
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    for (final c in otpControllers) {
      c.dispose();
    }
    for (final f in focusNodes) {
      f.dispose();
    }
    super.onClose();
  }
}
