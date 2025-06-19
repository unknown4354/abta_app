import 'package:get/get.dart';
import '../viewmodels/profile_viewmodel.dart';
import '../controllers/auth_controller_firebase.dart';
import '../services/firebase_auth_service.dart';
import '../services/profile_service.dart';

class ProfileBinding implements Bindings {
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

    // Register ProfileService if not already registered
    if (!Get.isRegistered<ProfileService>()) {
      Get.put<ProfileService>(ProfileService(), permanent: true);
    }

    Get.lazyPut<ProfileViewModel>(() => ProfileViewModel());
  }
}
