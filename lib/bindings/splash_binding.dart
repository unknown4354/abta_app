import 'package:get/get.dart';
import '../viewmodels/splash/splash_viewmodel.dart';

class SplashBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashViewModel>(() => SplashViewModel());
  }
}
