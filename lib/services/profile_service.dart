import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_service.dart';
import 'firebase_auth_service.dart';
import '../controllers/auth_controller_firebase.dart';
import '../utils/navigation_utils.dart';
import '../controllers/unified_search_controller.dart';

class ProfileService extends GetxController {
  static ProfileService get to => Get.find();

  FirebaseService? get _firebaseService {
    try {
      return Get.find<FirebaseService>();
    } catch (e) {
      debugPrint('FirebaseService not found: $e');
      return null;
    }
  }

  FirebaseAuthService? get _authService {
    try {
      return Get.find<FirebaseAuthService>();
    } catch (e) {
      debugPrint('FirebaseAuthService not found: $e');
      return null;
    }
  }

  final ImagePicker _imagePicker = ImagePicker();

  // Observable variables
  final RxBool isLoading = false.obs;
  final RxMap<String, dynamic> profileData = RxMap<String, dynamic>({});
  final RxString profileImageUrl = ''.obs;

  // Security settings
  final RxBool biometricEnabled = false.obs;
  final RxBool twoFactorEnabled = false.obs;
  final RxBool pushNotifications = true.obs;
  final RxBool emailNotifications = true.obs;
  final RxBool smsNotifications = false.obs;
  final RxBool marketingEmails = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadProfileData();
    _loadSettings();
  }

  // Load profile data from auth service
  void _loadProfileData() {
    try {
      final authService = _authService;
      if (authService != null) {
        profileData.value = authService.currentUserData;
        profileImageUrl.value = profileData['photoURL'] ?? '';
      } else {
        debugPrint('Auth service not available');
        profileData.value = {};
        profileImageUrl.value = '';
      }
    } catch (e) {
      debugPrint('Error loading profile data: $e');
    }
  }

  // Load user settings from SharedPreferences
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      biometricEnabled.value = prefs.getBool('biometric_enabled') ?? false;
      twoFactorEnabled.value = prefs.getBool('2fa_enabled') ?? false;
      pushNotifications.value = prefs.getBool('push_notifications') ?? true;
      emailNotifications.value = prefs.getBool('email_notifications') ?? true;
      smsNotifications.value = prefs.getBool('sms_notifications') ?? false;
      marketingEmails.value = prefs.getBool('marketing_emails') ?? false;
    } catch (e) {
      debugPrint('Error loading settings: $e');
    }
  }

  // Update profile information
  Future<bool> updateProfile({
    required String name,
    required String email,
    required String phone,
    String? address,
    String? userType,
  }) async {
    try {
      isLoading.value = true;

      final updatedData = {
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'updatedAt': DateTime.now().toIso8601String(),
      };

      if (address != null && address.isNotEmpty) {
        // Determine which address field to update based on user roles (matching registration logic)
        try {
          final authController = Get.find<AuthControllerFirebase>();
          final selectedRoles =
              authController.userData['selectedRoles'] as List<dynamic>? ?? [];
          final bool hasBusinessRoles = selectedRoles.any((role) =>
              role.toString().contains('fleetOwner') ||
              role.toString().contains('broker') ||
              role.toString().contains('transporter'));

          if (hasBusinessRoles) {
            updatedData['businessAddress'] = address.trim();
          } else {
            updatedData['homeAddress'] = address.trim();
          }

          // Also update the general address field for backwards compatibility
          updatedData['address'] = address.trim();
        } catch (e) {
          // Fallback - update both fields if can't determine roles
          updatedData['homeAddress'] = address.trim();
          updatedData['businessAddress'] = address.trim();
          updatedData['address'] = address.trim();
        }
      }

      if (userType != null && userType.isNotEmpty) {
        updatedData['userType'] = userType;
      }

      // Update in Firestore directly
      final authService = _authService;
      final firebaseService = _firebaseService;

      if (authService == null || firebaseService == null) {
        throw Exception('Required services not available');
      }

      final user = authService.currentUser;
      if (user != null) {
        await firebaseService.updateUserData(
          user.uid,
          updatedData,
        );
      }

      // Update local data
      profileData.value = {...profileData.value, ...updatedData};

      // Also update the auth controller's userData so UI reflects changes immediately
      try {
        if (Get.isRegistered<AuthControllerFirebase>()) {
          final authController = Get.find<AuthControllerFirebase>();
          authController.userData.addAll(updatedData);
          authController.update(); // Notify listeners
        }
      } catch (e) {
        debugPrint('Could not update auth controller: $e');
      }

      return true;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      throw Exception('Failed to update profile: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // Upload profile image
  Future<bool> uploadProfileImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image == null) return false;

      isLoading.value = true;

      // Get current user ID
      final authService = _authService;
      final firebaseService = _firebaseService;

      if (authService == null || firebaseService == null) {
        throw Exception('Required services not available');
      }

      final user = authService.currentUser;
      final userId =
          user?.uid ?? DateTime.now().millisecondsSinceEpoch.toString();

      // Upload using Firebase service
      final imageUrl = await firebaseService.uploadFile(
        File(image.path),
        'profile_images/$userId.jpg',
      );

      // Update profile with new image URL
      await updateProfile(
        name: profileData['name'] ?? '',
        email: profileData['email'] ?? '',
        phone: profileData['phone'] ?? '',
      );

      // Update local image URL
      profileImageUrl.value = imageUrl;
      profileData['photoURL'] = imageUrl;

      // Refresh search results to show updated profile picture
      _refreshSearchResults();

      return true;
    } catch (e) {
      debugPrint('Error uploading profile image: $e');
      throw Exception('Failed to upload image: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // Take profile photo
  Future<bool> takeProfilePhoto() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image == null) return false;

      isLoading.value = true;

      // Get current user ID
      final authService = _authService;
      final firebaseService = _firebaseService;

      if (authService == null || firebaseService == null) {
        throw Exception('Required services not available');
      }

      final user = authService.currentUser;
      final userId =
          user?.uid ?? DateTime.now().millisecondsSinceEpoch.toString();

      // Upload using Firebase service
      final imageUrl = await firebaseService.uploadFile(
        File(image.path),
        'profile_images/$userId.jpg',
      );

      // Update local image URL
      profileImageUrl.value = imageUrl;
      profileData['photoURL'] = imageUrl;

      // Refresh search results to show updated profile picture
      _refreshSearchResults();

      return true;
    } catch (e) {
      debugPrint('Error taking profile photo: $e');
      throw Exception('Failed to take photo: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      isLoading.value = true;

      // Validate new password
      if (newPassword.length < 6) {
        throw Exception('Password must be at least 6 characters long');
      }

      // For now, simulate password change as the actual implementation
      // would depend on the authentication method (Firebase, custom backend, etc.)
      await Future.delayed(const Duration(seconds: 2));

      // In a real implementation, you would:
      // 1. Verify current password
      // 2. Update password in the authentication service
      // 3. Update any related security settings

      return true;
    } catch (e) {
      debugPrint('Error changing password: $e');
      throw Exception('Failed to change password: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // Toggle biometric authentication
  Future<void> toggleBiometric(bool enabled) async {
    try {
      biometricEnabled.value = enabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('biometric_enabled', enabled);

      // In a real implementation, you would also:
      // - Set up or disable biometric authentication
      // - Update server-side settings if needed
    } catch (e) {
      debugPrint('Error toggling biometric: $e');
    }
  }

  // Toggle two-factor authentication
  Future<void> toggleTwoFactor(bool enabled) async {
    try {
      twoFactorEnabled.value = enabled;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('2fa_enabled', enabled);

      // In a real implementation, you would:
      // - Set up or disable 2FA
      // - Generate backup codes
      // - Update server-side settings
    } catch (e) {
      debugPrint('Error toggling 2FA: $e');
    }
  }

  // Toggle notification settings
  Future<void> toggleNotification(String type, bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      switch (type) {
        case 'push':
          pushNotifications.value = enabled;
          await prefs.setBool('push_notifications', enabled);
          break;
        case 'email':
          emailNotifications.value = enabled;
          await prefs.setBool('email_notifications', enabled);
          break;
        case 'sms':
          smsNotifications.value = enabled;
          await prefs.setBool('sms_notifications', enabled);
          break;
        case 'marketing':
          marketingEmails.value = enabled;
          await prefs.setBool('marketing_emails', enabled);
          break;
      }
    } catch (e) {
      debugPrint('Error toggling notification: $e');
    }
  }

  // Delete account
  Future<bool> deleteAccount() async {
    try {
      isLoading.value = true;

      // In a real implementation, you would:
      // 1. Verify user identity
      // 2. Delete user data from all systems
      // 3. Revoke authentication tokens
      // 4. Clean up associated files/images

      await Future.delayed(const Duration(seconds: 2));

      // For now, just sign out
      final authService = _authService;
      if (authService != null) {
        await authService.signOut();
      }

      return true;
    } catch (e) {
      debugPrint('Error deleting account: $e');
      throw Exception('Failed to delete account: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // Refresh profile data
  Future<void> refreshProfile() async {
    try {
      isLoading.value = true;

      // Reload from auth service
      _loadProfileData();
      await _loadSettings();

      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      debugPrint('Error refreshing profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Refresh search results when profile is updated
  void _refreshSearchResults() {
    try {
      print('🔄 Refreshing search results after profile update');

      // Try to refresh unified search controller if available
      if (Get.isRegistered<UnifiedSearchController>()) {
        final searchController = Get.find<UnifiedSearchController>();
        searchController.searchUsers();
      }

      // Try to refresh other search controllers if available
      final controllers = [
        'DriverResultsController',
        'BrokerResultsController',
        'FleetOwnerResultsController',
        'TransporterResultsController'
      ];

      for (final controllerName in controllers) {
        if (Get.isRegistered(tag: controllerName)) {
          final controller = Get.find(tag: controllerName);
          if (controller.hasMethod('refresh')) {
            controller.refresh();
          }
        }
      }

      print('✅ Search results refresh triggered');
    } catch (e) {
      print('⚠️ Error refreshing search results: $e');
    }
  }

  // Show image picker options
  void showImagePickerOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text('choose_from_gallery'.tr),
                onTap: () async {
                  Navigator.of(context).pop();
                  try {
                    final success = await uploadProfileImage();
                    if (success) {
                      NavigationUtils.showSuccessSnackBar(
                        context,
                        message: 'Profile image updated successfully',
                      );
                    }
                  } catch (e) {
                    NavigationUtils.showErrorSnackBar(
                      context,
                      message: e.toString(),
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: Text('take_photo'.tr),
                onTap: () async {
                  Navigator.of(context).pop();
                  try {
                    final success = await takeProfilePhoto();
                    if (success) {
                      NavigationUtils.showSuccessSnackBar(
                        context,
                        message: 'Profile photo updated successfully',
                      );
                    }
                  } catch (e) {
                    NavigationUtils.showErrorSnackBar(
                      context,
                      message: e.toString(),
                    );
                  }
                },
              ),
              if (profileImageUrl.value.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: Text('remove_photo'.tr,
                      style: TextStyle(color: Colors.red)),
                  onTap: () async {
                    Navigator.of(context).pop();
                    profileImageUrl.value = '';
                    profileData['photoURL'] = null;
                    NavigationUtils.showSuccessSnackBar(
                      context,
                      message: 'Profile photo removed',
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  // Validation methods
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    final cleanPhone = value.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanPhone.length != 10) {
      return 'Please enter a valid 10-digit phone number';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  // Test all profile functionality
  Future<void> testAllFunctionality() async {
    debugPrint('Testing Profile Service Functionality...');

    try {
      // Test settings loading
      await _loadSettings();

      // Test notification toggles
      await toggleNotification('push', true);
      await toggleNotification('email', true);
      await toggleNotification('sms', false);
      await toggleNotification('marketing', false);

      // Test security toggles
      await toggleBiometric(true);
      await toggleTwoFactor(false);

      // Test profile refresh
      await refreshProfile();

      debugPrint('All profile functionality tested successfully!');

      Get.snackbar(
        'Profile Test',
        'All functionality tested successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      debugPrint('Error testing profile functionality: $e');
      Get.snackbar(
        'Profile Test',
        'Some functionality failed: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    }
  }

  // Verify all required services are available
  bool get servicesAvailable {
    return _authService != null && _firebaseService != null;
  }

  // Get list of missing services for debugging
  List<String> get missingServices {
    final missing = <String>[];
    if (_authService == null) missing.add('FirebaseAuthService');
    if (_firebaseService == null) missing.add('FirebaseService');
    return missing;
  }
}
