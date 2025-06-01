import 'package:get/get.dart';
import '../viewmodels/auth/login_viewmodel.dart';

class LoginBinding implements Bindings {
  @override
  void dependencies() {
    // Check if LoginViewModel is already registered
    if (!Get.isRegistered<LoginViewModel>()) {
      Get.put<LoginViewModel>(LoginViewModel(), permanent: true);
    }
  }
}
