import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../../controllers/auth_controller_firebase.dart';

import '../../models/user_type.dart';
import '../../services/navigation_service.dart';
import '../../services/profile_service.dart';
import '../../utils/navigation_utils.dart';

import 'edit_profile_view.dart';
import 'notifications_view.dart';
import 'security_view.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get the auth controller and profile service
    final authController = Get.find<AuthControllerFirebase>();
    final profileService = Get.put(ProfileService());

    // Get theme colors from context
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF212121);
    final iconColor = isDark ? Colors.white : const Color(0xFF212121);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final dividerColor = isDark ? Colors.white24 : Colors.black12;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          Get.locale?.languageCode == 'hi' ? 'प्रोफ़ाइल' : 'Profile',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: iconColor),
          onPressed: () {
            try {
              NavigationUtils.pop(context);
            } catch (e) {
              debugPrint('Error during navigation: $e');
              Navigator.of(context).pop();
            }
          },
        ),
        actions: [
          Obx(
            () => profileService.isLoading.value
                ? Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16.0),
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.0,
                      valueColor: AlwaysStoppedAnimation<Color>(iconColor),
                    ),
                  )
                : IconButton(
                    icon: Icon(Icons.refresh, color: iconColor),
                    onPressed: () => profileService.refreshProfile(),
                    tooltip: Get.locale?.languageCode == 'hi'
                        ? 'प्रोफाइल डेटा रिफ्रेश करें'
                        : 'Refresh Profile Data',
                  ),
          ),
        ],
      ),
      body: Obx(() => SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Profile picture - show actual photo if available
                  Obx(() => Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor:
                                isDark ? Colors.grey[700] : Colors.grey[300],
                            backgroundImage: (profileService
                                    .profileImageUrl.value.isNotEmpty)
                                ? profileService.profileImageUrl.value
                                        .startsWith('data:')
                                    ? MemoryImage(_decodeBase64Image(
                                        profileService.profileImageUrl.value))
                                    : NetworkImage(profileService
                                        .profileImageUrl.value) as ImageProvider
                                : null,
                            child: (profileService
                                    .profileImageUrl.value.isEmpty)
                                ? Icon(Icons.person,
                                    size: 50,
                                    color: isDark ? Colors.black : Colors.white)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.camera_alt,
                                    color: Colors.white, size: 20),
                                onPressed: () {
                                  profileService
                                      .showImagePickerOptions(context);
                                },
                              ),
                            ),
                          ),
                        ],
                      )),
                  const SizedBox(height: 16),
                  // User's name - using displayName or name from Firestore
                  Text(
                    authController.userData.containsKey('displayName')
                        ? authController.userData['displayName'] ??
                            (Get.locale?.languageCode == 'hi'
                                ? 'उपयोगकर्ता'
                                : 'User')
                        : (authController.userData.containsKey('name')
                            ? authController.userData['name'] ??
                                (Get.locale?.languageCode == 'hi'
                                    ? 'उपयोगकर्ता'
                                    : 'User')
                            : (Get.locale?.languageCode == 'hi'
                                ? 'उपयोगकर्ता'
                                : 'User')),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // User's email
                  if (authController.userData.containsKey('email') &&
                      authController.userData['email'] != null)
                    Text(
                      authController.userData['email'],
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? Colors.grey[400] : Colors.grey[700],
                      ),
                    ),
                  const SizedBox(height: 6),
                  // User's phone number
                  if ((authController.userData.containsKey('phone') &&
                          authController.userData['phone'] != null) ||
                      (authController.userData.containsKey('phoneNumber') &&
                          authController.userData['phoneNumber'] != null))
                    Text(
                      authController.userData.containsKey('phone') &&
                              authController.userData['phone'] != null
                          ? authController.userData['phone']
                          : authController.userData['phoneNumber'] ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[700],
                      ),
                    ),

                  // Additional user information if available
                  if (authController.userData.containsKey('address') &&
                      authController.userData['address'] != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Text(
                        authController.userData['address'],
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.grey[400] : Colors.grey[700],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                  // User type information if available
                  // Display user roles (supporting multiple roles)
                  if (authController.isAuthenticated)
                    Container(
                      margin: const EdgeInsets.only(top: 12.0),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            authController.getUserRoles().map((roleString) {
                          // Convert string to UserType enum
                          UserType role;
                          switch (roleString) {
                            case 'UserType.driver':
                              role = UserType.driver;
                              break;
                            case 'UserType.fleetOwner':
                              role = UserType.fleetOwner;
                              break;
                            case 'UserType.broker':
                              role = UserType.broker;
                              break;
                            case 'UserType.transporter':
                              role = UserType.transporter;
                              break;
                            default:
                              role = UserType.driver;
                          }
                          Color roleColor = Colors.grey; // Default color
                          switch (role) {
                            case UserType.driver:
                              roleColor = Colors.orange;
                              break;
                            case UserType.fleetOwner:
                              roleColor = Colors.blue;
                              break;
                            case UserType.broker:
                              roleColor = Colors.teal;
                              break;
                            case UserType.transporter:
                              roleColor = Colors.amber;
                              break;
                          }

                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12.0, vertical: 6.0),
                            decoration: BoxDecoration(
                              color: roleColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: roleColor.withOpacity(0.5),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              role.displayName,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: roleColor.withOpacity(0.9),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                  const SizedBox(height: 32),
                  _buildProfileItem(
                      context,
                      Icons.person_outline,
                      Get.locale?.languageCode == 'hi'
                          ? 'प्रोफाइल संपादित करें'
                          : 'Edit Profile',
                      cardColor: cardColor,
                      textColor: textColor,
                      iconColor: iconColor,
                      dividerColor: dividerColor, onTap: () {
                    try {
                      NavigationService.to.navigateToPage(EditProfileView());
                    } catch (e) {
                      debugPrint('Error navigating to edit profile: $e');
                      NavigationUtils.showErrorSnackBar(
                        context,
                        message: 'failed_to_open_edit_profile'.tr,
                      );
                    }
                  }),
                  _buildProfileItem(
                      context,
                      Icons.notifications_outlined,
                      Get.locale?.languageCode == 'hi'
                          ? 'अधिसूचनाएं'
                          : 'Notifications',
                      cardColor: cardColor,
                      textColor: textColor,
                      iconColor: iconColor,
                      dividerColor: dividerColor, onTap: () {
                    NavigationService.to.navigateToPage(NotificationsView());
                  }),
                  _buildProfileItem(context, Icons.security_outlined,
                      Get.locale?.languageCode == 'hi' ? 'सुरक्षा' : 'Security',
                      cardColor: cardColor,
                      textColor: textColor,
                      iconColor: iconColor,
                      dividerColor: dividerColor, onTap: () {
                    NavigationService.to.navigateToPage(SecurityView());
                  }),
                  _buildProfileItem(
                      context,
                      Icons.help_outline,
                      Get.locale?.languageCode == 'hi'
                          ? 'सहायता और समर्थन'
                          : 'Help & Support',
                      cardColor: cardColor,
                      textColor: textColor,
                      iconColor: iconColor,
                      dividerColor: dividerColor, onTap: () {
                    NavigationService.to.toHelp();
                  }),
                  // Enhanced logout functionality
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: dividerColor),
                    ),
                    child: ListTile(
                      leading: Icon(
                        Icons.logout,
                        color: Colors.red,
                      ),
                      title: Text(
                        Get.locale?.languageCode == 'hi' ? 'लॉगआउट' : 'Logout',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        Get.locale?.languageCode == 'hi'
                            ? 'अपने खाते से साइन आउट करें'
                            : 'Sign out of your account',
                      ),
                      onTap: () async {
                        try {
                          final authController =
                              Get.find<AuthControllerFirebase>();
                          await authController.logout();
                          debugPrint('logout_successful_from_profile'.tr);
                        } catch (e) {
                          NavigationUtils.showErrorSnackBar(
                            context,
                            message: 'failed_to_logout'.tr,
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          )),
    );
  }

  // Helper method to decode base64 images
  Uint8List _decodeBase64Image(String base64String) {
    // Remove the data URL prefix if present
    final base64Data = base64String.split(',').last;
    return base64Decode(base64Data);
  }

  Widget _buildProfileItem(
    BuildContext context,
    IconData icon,
    String title, {
    required Color cardColor,
    required Color textColor,
    required Color iconColor,
    required Color dividerColor,
    bool isLogout = false,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: dividerColor),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isLogout ? Colors.red : iconColor,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isLogout ? Colors.red : textColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: isLogout ? null : Icon(Icons.chevron_right, color: iconColor),
        onTap: onTap,
      ),
    );
  }
}
