import 'package:get/get.dart';
import '../../services/auth_service_msg91.dart';
import '../../routes/app_routes.dart';
import '../../main.dart'; // For appPrint function

class LoginViewModel extends GetxController {
  final AuthServiceMSG91 _authService = Get.find<AuthServiceMSG91>();

  // Observable properties
  final RxString phoneNumber = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString sessionId = ''.obs;

  // Phone number validation
  bool get isPhoneNumberValid => phoneNumber.value.length == 10;

  @override
  void onInit() {
    super.onInit();
    _initializeController();
  }

  void _initializeController() {
    // Initialize any required services or data
    appPrint('LoginViewModel initialized');
  }

  /// Send OTP to the provided phone number
  Future<void> sendOTP() async {
    if (!isPhoneNumberValid) {
      _showError('Please enter a valid 10-digit phone number');
      return;
    }

    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';

    try {
      final result = await _authService.sendOTP(phoneNumber.value);

      if (result['success']) {
        sessionId.value = result['sessionId'];
        // Navigate to OTP verification screen
        Get.toNamed(
          AppRoutes.VERIFY_OTP,
          arguments: {
            'phoneNumber': phoneNumber.value,
            'sessionId': sessionId.value,
          },
        );
        appPrint('OTP sent successfully to ${phoneNumber.value}');
      } else {
        _showError(result['message'] ?? 'Failed to send OTP');
      }
    } catch (e) {
      appPrint('Error sending OTP: $e');
      _showError('Failed to send OTP. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  /// Update phone number
  void updatePhoneNumber(String value) {
    phoneNumber.value = value;
    // Clear error when user starts typing
    if (hasError.value) {
      hasError.value = false;
      errorMessage.value = '';
    }
  }

  /// Show error message
  void _showError(String message) {
    hasError.value = true;
    errorMessage.value = message;
    appPrint('Login error: $message');
  }

  /// Clear all form data
  void clearForm() {
    phoneNumber.value = '';
    sessionId.value = '';
    hasError.value = false;
    errorMessage.value = '';
    isLoading.value = false;
  }

  @override
  void onClose() {
    clearForm();
    super.onClose();
  }
}
