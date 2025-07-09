import 'package:get/get.dart';
import '../controllers/auth_controller_firebase.dart';
import '../services/firebase_auth_service.dart';
import '../services/user_favorites_service.dart';
import '../services/profanity_filter_service.dart';
// import '../services/profile_sharing_service.dart'; // Commented out due to analyzer issues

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

    // Initialize user favorites service
    if (!Get.isRegistered<UserFavoritesService>()) {
      Get.put<UserFavoritesService>(UserFavoritesService(), permanent: true);
    }

    // Initialize profanity filter service
    if (!Get.isRegistered<ProfanityFilterService>()) {
      Get.put<ProfanityFilterService>(ProfanityFilterService(),
          permanent: true);
    }

    // Initialize profile sharing service - commented out due to analyzer issues
    // if (!Get.isRegistered<ProfileSharingService>()) {
    //   Get.put<ProfileSharingService>(ProfileSharingService(), permanent: true);
    // }
  }
}
