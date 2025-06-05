import 'package:get/get.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../controllers/auth_controller.dart';
import '../controllers/auth_controller_msg91.dart';

class SettingsBinding implements Bindings {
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

    Get.lazyPut<SettingsViewModel>(() => SettingsViewModel());
  }
}
