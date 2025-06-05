import 'package:get/get.dart';
import '../viewmodels/profile_viewmodel.dart';
import '../controllers/auth_controller.dart';
import '../controllers/auth_controller_msg91.dart';
import '../services/profile_service.dart';

class ProfileBinding implements Bindings {
  @override
  void dependencies() {
    // Ensure AuthControllerMSG91 is available
    if (!Get.isRegistered<AuthControllerMSG91>()) {
      Get.put<AuthControllerMSG91>(AuthControllerMSG91(), permanent: true);
    }

    // Register the legacy AuthController for backward compatibility
    if (!Get.isRegistered<AuthController>()) {
      Get.put<AuthController>(AuthController(), permanent: true);
    }

    // Register ProfileService if not already registered
    if (!Get.isRegistered<ProfileService>()) {
      Get.put<ProfileService>(ProfileService(), permanent: true);
    }

    Get.lazyPut<ProfileViewModel>(() => ProfileViewModel());
  }
}
