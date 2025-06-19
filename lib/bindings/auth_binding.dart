import 'package:get/get.dart';
import '../controllers/auth_controller_firebase.dart';
import '../services/firebase_auth_service.dart';

class AuthBinding implements Bindings {
  @override
  void dependencies() {
    // Initialize Firebase auth service
    if (!Get.isRegistered<FirebaseAuthService>()) {
      Get.put<FirebaseAuthService>(FirebaseAuthService(), permanent: true);
    }

    // Initialize Firebase auth controller
    if (!Get.isRegistered<AuthControllerFirebase>()) {
      Get.put<AuthControllerFirebase>(AuthControllerFirebase(),
          permanent: true);
    }
  }
}
