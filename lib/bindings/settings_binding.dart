import 'package:get/get.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../services/settings_service.dart';
import '../controllers/auth_controller_firebase.dart';
import '../services/firebase_auth_service.dart';
import '../services/logout_service.dart';

class SettingsBinding implements Bindings {
  @override
  void dependencies() {
    // Ensure Firebase auth service is available
    if (!Get.isRegistered<FirebaseAuthService>()) {
      Get.put<FirebaseAuthService>(FirebaseAuthService(), permanent: true);
    }

    // Ensure Firebase auth controller is available
    if (!Get.isRegistered<AuthControllerFirebase>()) {
      Get.put<AuthControllerFirebase>(AuthControllerFirebase(),
          permanent: true);
    }

    // Ensure logout service is available
    if (!Get.isRegistered<LogoutService>()) {
      Get.put<LogoutService>(LogoutService(), permanent: true);
    }

    // Register SettingsService
    if (!Get.isRegistered<SettingsService>()) {
      Get.put<SettingsService>(SettingsService(), permanent: true);
    }

    // Register SettingsViewModel
    Get.lazyPut<SettingsViewModel>(() => SettingsViewModel());
  }
}
