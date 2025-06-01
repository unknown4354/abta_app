import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/robust_otp_service.dart';
import '../utils/security_utils.dart';
import 'dart:async';

/// Robust OTP Controller with comprehensive security and UI management
class RobustOTPController extends GetxController {
  final RobustOTPService _otpService = Get.find<RobustOTPService>();

  // Form controllers
  final phoneController = TextEditingController();
  final List<TextEditingController> otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> otpFocusNodes = List.generate(6, (_) => FocusNode());

  // Observable states
  final RxBool isPhoneValid = false.obs;
  final RxBool isOtpValid = false.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString successMessage = ''.obs;
  final RxBool showOtpScreen = false.obs;
  final RxInt currentStep = 1.obs; // 1 = phone, 2 = otp, 3 = success

  // OTP input management
  final RxBool isOtpComplete = false.obs;
  final RxString maskedPhoneNumber = ''.obs;

  // Security indicators
  final RxBool isSecureConnection = true.obs;
  final RxString securityLevel = 'High'.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeController();
  }

  @override
  void onClose() {
    _disposeResources();
    super.onClose();
  }

  /// Initialize controller with listeners and validation
  void _initializeController() {
    // Phone number validation listener
    phoneController.addListener(_validatePhoneNumber);

    // OTP input listeners
    for (int i = 0; i < 6; i++) {
      otpControllers[i].addListener(() => _validateOtpInput(i));

      // Focus management for OTP fields
      otpFocusNodes[i].addListener(() {
        if (otpFocusNodes[i].hasFocus) {
          otpControllers[i].selection = TextSelection(
            baseOffset: 0,
            extentOffset: otpControllers[i].text.length,
          );
        }
      });
    }

    // Listen to OTP service state changes
    ever(_otpService.remainingTime.obs, (time) {
      if (time == 0 && showOtpScreen.value) {
        _showTimeoutDialog();
      }
    });

    ever(_otpService.isBlocked.obs, (blocked) {
      if (blocked) {
        _showBlockedDialog();
      }
    });
  }

  /// Validate phone number input
  void _validatePhoneNumber() {
    final phone = phoneController.text.trim();
    isPhoneValid.value = SecurityUtils.isValidPhoneNumber(phone);

    if (phone.isNotEmpty && !isPhoneValid.value) {
      errorMessage.value = 'Please enter a valid 10-digit mobile number';
    } else {
      errorMessage.value = '';
    }
  }

  /// Validate OTP input for specific field
  void _validateOtpInput(int index) {
    final value = otpControllers[index].text;

    // Handle pasted OTP
    if (value.length > 1) {
      _handlePastedOtp(value);
      return;
    }

    // Single character input
    if (value.isNotEmpty && SecurityUtils.isNumeric(value)) {
      if (index < 5) {
        otpFocusNodes[index + 1].requestFocus();
      } else {
        otpFocusNodes[index].unfocus();
      }
    } else if (value.isEmpty && index > 0) {
      otpFocusNodes[index - 1].requestFocus();
    }

    _checkOtpComplete();
  }

  /// Handle pasted OTP
  void _handlePastedOtp(String pastedValue) {
    final cleanOtp = SecurityUtils.cleanPhoneNumber(pastedValue);

    if (cleanOtp.length == 6 && SecurityUtils.isValidOTP(cleanOtp)) {
      for (int i = 0; i < 6; i++) {
        otpControllers[i].text = cleanOtp[i];
      }
      otpFocusNodes[5].requestFocus();
      _checkOtpComplete();
    } else {
      _showError('Invalid OTP format');
    }
  }

  /// Check if OTP input is complete
  void _checkOtpComplete() {
    final otp = otpControllers.map((c) => c.text).join();
    isOtpComplete.value = otp.length == 6;
    isOtpValid.value = SecurityUtils.isValidOTP(otp);

    if (isOtpComplete.value && !isOtpValid.value) {
      errorMessage.value = 'Invalid OTP pattern detected';
    } else {
      errorMessage.value = '';
    }
  }

  /// Send OTP to phone number
  Future<void> sendOTP() async {
    if (!isPhoneValid.value || isLoading.value) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final phone = phoneController.text.trim();
      final result = await _otpService.sendOTP(phone);

      if (result.isSuccess) {
        currentStep.value = 2;
        showOtpScreen.value = true;
        maskedPhoneNumber.value = _maskPhoneNumber(phone);
        successMessage.value = result.message;

        // Focus on first OTP field
        await Future.delayed(const Duration(milliseconds: 300));
        otpFocusNodes[0].requestFocus();

        _showSuccess('OTP sent successfully!');
      } else {
        _showError(result.message);
      }
    } catch (e) {
      _showError('Failed to send OTP. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  /// Verify OTP
  Future<void> verifyOTP() async {
    if (!isOtpComplete.value || !isOtpValid.value || isLoading.value) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final otp = otpControllers.map((c) => c.text).join();
      final result = await _otpService.verifyOTP(otp);

      if (result.isSuccess) {
        currentStep.value = 3;
        successMessage.value = result.message;

        _showSuccess('Phone number verified successfully!');

        // Navigate to next screen after delay
        await Future.delayed(const Duration(seconds: 2));
        Get.offAllNamed('/home');
      } else {
        _showError(result.message);
        _clearOtpFields();
      }
    } catch (e) {
      _showError('Verification failed. Please try again.');
      _clearOtpFields();
    } finally {
      isLoading.value = false;
    }
  }

  /// Resend OTP
  Future<void> resendOTP() async {
    if (!_otpService.canResendOtp || isLoading.value) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _otpService.resendOTP();

      if (result.isSuccess) {
        _clearOtpFields();
        otpFocusNodes[0].requestFocus();
        _showSuccess('OTP resent successfully!');
      } else {
        _showError(result.message);
      }
    } catch (e) {
      _showError('Failed to resend OTP. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  /// Go back to phone input screen
  void goBackToPhoneInput() {
    currentStep.value = 1;
    showOtpScreen.value = false;
    _clearOtpFields();
    _otpService.cancelOTPSession();
    errorMessage.value = '';
    successMessage.value = '';
  }

  /// Clear OTP input fields
  void _clearOtpFields() {
    for (final controller in otpControllers) {
      controller.clear();
    }
    isOtpComplete.value = false;
    isOtpValid.value = false;
  }

  /// Mask phone number for display
  String _maskPhoneNumber(String phone) {
    if (phone.length >= 10) {
      return '${phone.substring(0, 2)}XXXXXXX${phone.substring(9)}';
    }
    return phone;
  }

  /// Show error message
  void _showError(String message) {
    errorMessage.value = message;
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.withOpacity(0.1),
      colorText: Colors.red[800],
      icon: const Icon(Icons.error_outline, color: Colors.red),
      duration: const Duration(seconds: 4),
    );
  }

  /// Show success message
  void _showSuccess(String message) {
    successMessage.value = message;
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withOpacity(0.1),
      colorText: Colors.green[800],
      icon: const Icon(Icons.check_circle_outline, color: Colors.green),
      duration: const Duration(seconds: 3),
    );
  }

  /// Show timeout dialog
  void _showTimeoutDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Session Expired'),
        content: const Text(
            'Your OTP session has expired. Please request a new OTP.'),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              goBackToPhoneInput();
            },
            child: const Text('Request New OTP'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  /// Show blocked dialog
  void _showBlockedDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Temporarily Blocked'),
        content: const Text(
            'Your number has been temporarily blocked due to multiple failed attempts. '
            'Please try again after 24 hours.'),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              Get.offAllNamed('/login');
            },
            child: const Text('OK'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  /// Get remaining time formatted
  String get remainingTimeFormatted => _otpService.remainingTimeFormatted;

  /// Get remaining attempts
  int get remainingAttempts => _otpService.remainingAttempts;

  /// Check if can resend OTP
  bool get canResendOtp => _otpService.canResendOtp;

  /// Get current phone number
  String get currentPhoneNumber => _otpService.currentPhoneNumber;

  /// Check if OTP is sent
  bool get isOtpSent => _otpService.isOtpSent;

  /// Check if currently verifying
  bool get isVerifying => _otpService.isVerifying;

  /// Check if sending OTP
  bool get isSendingOtp => _otpService.isSendingOtp;

  /// Check if blocked
  bool get isBlocked => _otpService.isBlocked;

  /// Dispose resources
  void _disposeResources() {
    phoneController.dispose();
    for (final controller in otpControllers) {
      controller.dispose();
    }
    for (final focusNode in otpFocusNodes) {
      focusNode.dispose();
    }
  }
}
