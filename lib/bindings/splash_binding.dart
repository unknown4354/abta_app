import 'package:get/get.dart';
import '../controllers/theme_controller.dart';
import '../controllers/auth_controller.dart';
import '../viewmodels/splash_viewmodel.dart';

class SplashBinding implements Bindings {
  @override
  void dependencies() {
    // Ensure core controllers are available
    Get.lazyPut<ThemeController>(() => ThemeController(), fenix: true);
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);

    // SplashViewModel for MVM pattern
    Get.lazyPut<SplashViewModel>(() => SplashViewModel());
  }
}
