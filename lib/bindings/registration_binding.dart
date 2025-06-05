import 'package:get/get.dart';
import '../controllers/auth_controller_msg91.dart';
import '../services/auth_service_msg91.dart';
import '../services/msg91_service.dart';

class RegistrationBinding implements Bindings {
  @override
  void dependencies() {
    // Initialize MSG91 services if not already registered
    if (!Get.isRegistered<MSG91Service>()) {
      Get.put<MSG91Service>(MSG91Service(), permanent: true);
    }

    if (!Get.isRegistered<AuthServiceMSG91>()) {
      Get.put<AuthServiceMSG91>(AuthServiceMSG91(), permanent: true);
    }

    // Initialize auth controller if not already registered
    if (!Get.isRegistered<AuthControllerMSG91>()) {
      Get.put<AuthControllerMSG91>(AuthControllerMSG91(), permanent: true);
    }
  }
}
