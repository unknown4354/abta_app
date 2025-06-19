import 'package:get/get.dart';
import '../controllers/auth_controller_firebase.dart';
import '../services/firebase_auth_service.dart';
import '../services/firebase_service.dart';
import '../services/image_upload_service.dart';

class RegistrationBinding implements Bindings {
  @override
  void dependencies() {
    // Initialize Firebase service
    if (!Get.isRegistered<FirebaseService>()) {
      Get.put<FirebaseService>(FirebaseService(), permanent: true);
    }

    // Initialize Firebase auth service
    if (!Get.isRegistered<FirebaseAuthService>()) {
      Get.put<FirebaseAuthService>(FirebaseAuthService(), permanent: true);
    }

    // Initialize Firebase auth controller
    if (!Get.isRegistered<AuthControllerFirebase>()) {
      Get.put<AuthControllerFirebase>(AuthControllerFirebase(),
          permanent: true);
    }

    // Initialize Image upload service
    if (!Get.isRegistered<ImageUploadService>()) {
      Get.put<ImageUploadService>(ImageUploadService(), permanent: true);
    }
  }
}
