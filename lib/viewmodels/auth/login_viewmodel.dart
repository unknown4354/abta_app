import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/firebase_service.dart';
// ignore: unused_import
import '../../views/home/home_view.dart';

class LoginViewModel extends GetxController {
  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final FirebaseService _firebaseService = Get.find<FirebaseService>();

  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var otpSent = false.obs;
  var verificationId = ''.obs;
  var countdown = 60.obs;
  var canResend = false.obs;
  var isPasswordVisible = false.obs;

  @override
  void onInit() {
    super.onInit();
    phoneController.addListener(_validatePhone);
  }

  void _validatePhone() {
    if (isClosed || phoneController.text == null) return;

    final phone = phoneController.text.trim();
    if (phone.length == 10 && int.tryParse(phone) != null) {
      // Phone is valid
    }
  }

  void startPhoneLogin() async {
    if (isClosed) return;

    errorMessage.value = '';

    String phone = phoneController.text.trim();
    if (phone.isEmpty) {
      errorMessage.value = 'Please enter your phone number';
      return;
    }

    if (phone.length != 10 || int.tryParse(phone) == null) {
      errorMessage.value = 'Enter a valid 10-digit Phone Number';
      return;
    }

    isLoading.value = true;

    try {
      Get.snackbar(
        'Verifying',
        'Verifying your phone number in the background...',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );

      bool isDevMode = _firebaseService.isDevMode;

      await _firebaseService.sendOTP(phone);

      otpSent.value = true;
      startCountdown();

      Get.snackbar(
        'OTP Sent',
        'OTP sent to your phone successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.1),
        colorText: Colors.green,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      if (e is FirebaseAuthException) {
        switch (e.code) {
          case 'invalid-phone-number':
            errorMessage.value = 'Invalid phone number format';
            break;
          default:
            errorMessage.value = 'Failed to send OTP: ${e.message}';
        }
      } else {
        errorMessage.value = 'An error occurred: $e';
      }
    } finally {
      isLoading.value = false;
    }
  }

  void verifyOTP() async {
    if (isClosed) return;

    errorMessage.value = '';

    String otp = otpController.text.trim();
    if (otp.isEmpty) {
      errorMessage.value = 'Please enter the OTP';
      return;
    }

    if (otp.length < 6 || int.tryParse(otp) == null) {
      errorMessage.value = 'Enter a valid 6-digit OTP';
      return;
    }

    isLoading.value = true;

    try {
      await _firebaseService.verifyOTP(otp);

      if (_firebaseService.user.value != null) {
        Get.offAllNamed('/home');
      } else {
        errorMessage.value = 'Failed to authenticate. No user returned.';
      }
    } catch (e) {
      if (e is FirebaseAuthException) {
        switch (e.code) {
          case 'invalid-verification-code':
            errorMessage.value = 'Invalid OTP. Please check and try again.';
            break;
          case 'invalid-verification-id':
            errorMessage.value =
                'Invalid verification session. Please request a new OTP.';
            break;
          case 'operation-not-allowed':
            if (_firebaseService.isDevMode) {
              errorMessage.value =
                  'Auth provider not enabled in Firebase console. Please enable Phone authentication.';
            } else {
              errorMessage.value = 'This operation is not allowed.';
            }
            break;
          default:
            errorMessage.value = 'Verification failed: ${e.message}';
        }
      } else {
        errorMessage.value = 'An error occurred: $e';
      }
    } finally {
      isLoading.value = false;
    }
  }

  void resendOTP() async {
    if (isClosed) return;
    if (!canResend.value) return;

    canResend.value = false;
    isLoading.value = true;

    try {
      await _firebaseService.sendOTP(phoneController.text.trim());

      startCountdown();

      Get.snackbar(
        'OTP Sent',
        'A new OTP has been sent to your phone',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.1),
        colorText: Colors.green,
      );
    } catch (e) {
      errorMessage.value = 'Failed to resend OTP: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void startCountdown() {
    if (isClosed) return;

    countdown.value = 60;
    canResend.value = false;

    Future.doWhile(() async {
      if (isClosed) return false;
      await Future.delayed(const Duration(seconds: 1));
      countdown.value--;
      if (countdown.value <= 0) {
        canResend.value = true;
        return false;
      }
      return true;
    });
  }

  void onLogin() async {
    errorMessage.value = '';

    // Validate inputs
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      errorMessage.value = 'Please fill in all fields';
      return;
    }

    isLoading.value = true;

    try {
      await _firebaseService.loginWithEmailAndPassword(email, password);
      Get.offAllNamed('/home');
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          errorMessage.value = 'No user found with this email';
          break;
        case 'wrong-password':
          errorMessage.value = 'Incorrect password';
          break;
        default:
          errorMessage.value = 'Login failed: ${e.message}';
      }
    } catch (e) {
      errorMessage.value = 'An error occurred: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void onForgotPassword() async {
    String email = emailController.text.trim();

    if (email.isEmpty) {
      errorMessage.value = 'Please enter your email address';
      return;
    }

    isLoading.value = true;

    try {
      await _firebaseService.resetPassword(email);
      Get.snackbar(
        'Password Reset',
        'Password reset link sent to your email',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.withOpacity(0.1),
        colorText: Colors.green,
      );
    } catch (e) {
      errorMessage.value = 'Failed to send reset email: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  @override
  void onClose() {
    try {
      if (phoneController != null) {
        phoneController.removeListener(_validatePhone);
      }

      phoneController.dispose();
      otpController.dispose();
      emailController.dispose();
      passwordController.dispose();
    } catch (e) {
      debugPrint('Error disposing controllers: $e');
    }
    super.onClose();
  }
}
