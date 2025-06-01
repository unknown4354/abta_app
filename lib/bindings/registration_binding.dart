import 'package:get/get.dart';
import '../views/auth/registration_view.dart';
import '../services/auth_service.dart';

class RegistrationBinding implements Bindings {
  @override
  void dependencies() {
    // Ensure AuthService is available
    if (!Get.isRegistered<AuthService>()) {
      Get.put(AuthService(), permanent: true);
    }

    // Register RegistrationController
    Get.lazyPut(() => RegistrationController());
  }
}
