import 'package:get/get.dart';
import '../controllers/auth_controller_firebase.dart';
import '../services/navigation_service.dart';

class HomeViewModel extends GetxController {
  final AuthControllerFirebase _authController =
      Get.find<AuthControllerFirebase>();
  final NavigationService _navigationService = Get.find<NavigationService>();

  // Reactive variables
  final RxBool isLoading = false.obs;

  // User data
  Map<String, dynamic> get userData => _authController.userData;

  @override
  void onInit() {
    super.onInit();
    fetchUserData();
  }

  Future<void> fetchUserData() async {
    isLoading.value = true;
    try {
      // Firebase auth controller automatically manages user data
      // No need to manually refresh
    } catch (e) {
      // Handle error
    } finally {
      isLoading.value = false;
    }
  }

  void navigateToProfile() {
    _navigationService.toProfile();
  }

  void navigateToSettings() {
    _navigationService.toSettings();
  }

  void navigateToDirectory() {
    _navigationService.toDirectory();
  }

  void navigateToBrokers() {
    _navigationService.toBrokers();
  }

  void navigateToTransporters() {
    _navigationService.toTransporters();
  }

  void navigateToHelp() {
    _navigationService.toHelp();
  }

  void logout() async {
    isLoading.value = true;
    try {
      // Perform logout
      await _authController.logout();

      // Navigation is handled inside the logout method
    } catch (e) {
      // Handle error
    } finally {
      isLoading.value = false;
    }
  }
}
