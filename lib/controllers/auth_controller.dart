import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import '../services/auth_service_msg91.dart';
import 'auth_controller_msg91.dart';

/// Legacy AuthController for backward compatibility
///
/// This controller provides a compatibility layer for existing code
/// that references the old AuthController. It delegates to the new
/// MSG91-based authentication system.
@Deprecated('Use AuthControllerMSG91 instead')
class AuthController extends GetxController {
  // Delegate to the MSG91 auth controller
  AuthControllerMSG91 get _msg91Controller => Get.find<AuthControllerMSG91>();
  AuthServiceMSG91 get _authService => Get.find<AuthServiceMSG91>();

  // Observable authentication state
  RxBool get isAuthenticated => _msg91Controller.isAuthenticated.obs;

  // User data
  Map<String, dynamic> get userData => _msg91Controller.userData;

  // Loading state
  bool get isLoading => _msg91Controller.isLoading;

  @override
  void onInit() {
    super.onInit();
    debugPrint(
        'Legacy AuthController initialized - delegating to MSG91Controller');
  }

  /// Send OTP (delegates to MSG91 controller)
  Future<void> sendOTP(String phoneNumber) async {
    return await _msg91Controller.sendOTP(phoneNumber);
  }

  /// Verify OTP (delegates to MSG91 controller)
  Future<void> verifyOTP(String otp) async {
    return await _msg91Controller.verifyOTP(otp);
  }

  /// Sign out (delegates to MSG91 controller)
  Future<void> signOut() async {
    return await _msg91Controller.signOut();
  }

  /// Check if user is authenticated
  bool get isAuth => _authService.isAuthenticated;

  /// Get user display name
  String getDisplayName() {
    return _msg91Controller.getDisplayName();
  }

  /// Get user data
  Map<String, dynamic> getCurrentUserData() {
    return _msg91Controller.userData;
  }

  /// Update user profile
  Future<void> updateProfile(Map<String, dynamic> data) async {
    return await _msg91Controller.updateUserProfile(data);
  }

  /// Check if user data is complete
  bool isUserDataComplete() {
    return _msg91Controller.isUserDataComplete();
  }

  /// Refresh user data (delegates to MSG91 controller)
  Future<void> refreshUserData() async {
    return await _msg91Controller.refreshUserData();
  }

  /// Logout (delegates to MSG91 controller signOut)
  Future<void> logout() async {
    return await _msg91Controller.logout();
  }
}
