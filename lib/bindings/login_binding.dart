import 'package:get/get.dart';
import '../viewmodels/auth/login_viewmodel.dart';
import '../services/firebase_auth_service.dart';

class LoginBinding implements Bindings {
  @override
  void dependencies() {
    // Ensure FirebaseAuthService is available before creating LoginViewModel
    if (!Get.isRegistered<FirebaseAuthService>()) {
      Get.put<FirebaseAuthService>(FirebaseAuthService(), permanent: true);
    }

    // Check if LoginViewModel is already registered
    if (!Get.isRegistered<LoginViewModel>()) {
      Get.put<LoginViewModel>(LoginViewModel(), permanent: true);
    }
  }
}
