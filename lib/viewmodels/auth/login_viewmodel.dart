import 'package:get/get.dart';
import '../../services/firebase_auth_service.dart';
import '../../routes/app_routes.dart';
import '../../main.dart'; // For appPrint function

class LoginViewModel extends GetxController {
  late final FirebaseAuthService _authService;

  @override
  void onInit() {
    super.onInit();
    _initializeController();
  }

  void _initializeController() {
    try {
      // Get the auth service - it should be available by now
      _authService = Get.find<FirebaseAuthService>();
      appPrint('LoginViewModel initialized with FirebaseAuthService');
    } catch (e) {
      appPrint('Error initializing LoginViewModel: $e');
      // Create a fallback service if needed
      if (!Get.isRegistered<FirebaseAuthService>()) {
        Get.put<FirebaseAuthService>(FirebaseAuthService(), permanent: true);
        _authService = Get.find<FirebaseAuthService>();
      }
    }
  }

  // Observable properties
  final RxString phoneNumber = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString sessionId = ''.obs;

  // Phone number validation
  bool get isPhoneNumberValid => phoneNumber.value.length == 10;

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
      await _authService.sendOTP(
        phoneNumber: phoneNumber.value,
        verificationCompleted: (credential) async {
          // Auto-verification completed (Android only)
          appPrint('Auto-verification completed');
          // Handle auto verification if needed
          // You might want to automatically verify the user here
        },
        verificationFailed: (exception) async {
          appPrint('Verification failed: ${exception.message}');
          _showError(exception.message ?? 'Verification failed');
        },
        codeSent: (verificationId, resendToken) async {
          sessionId.value = verificationId;
          // Navigate to OTP verification screen
          Get.toNamed(
            AppRoutes.VERIFY_OTP,
            arguments: {
              'phoneNumber': phoneNumber.value,
              'sessionId': sessionId.value,
            },
          );
          appPrint('OTP sent successfully to ${phoneNumber.value}');
        },
        codeAutoRetrievalTimeout: (verificationId) async {
          appPrint(
              'Auto-retrieval timeout for verification ID: $verificationId');
          sessionId.value = verificationId;
        },
      );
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
