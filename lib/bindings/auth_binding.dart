import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../viewmodels/auth_viewmodel.dart';

class AuthBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AuthController>(() => AuthController(), fenix: true);
    Get.lazyPut<AuthViewModel>(() => AuthViewModel());

   
  }
}
