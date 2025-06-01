import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/theme_controller.dart';
import '../../services/navigation_service.dart';
import '../../utils/navigation_utils.dart';
import '../../widgets/logout_widget.dart';
import 'edit_profile_view.dart';
import 'notifications_view.dart';
import 'security_view.dart';
import 'change_password_view.dart';
import 'logout_confirmation_view.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get the auth controller
    final authController = Get.find<AuthController>();

    // Get theme colors from context
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF212121);
    final iconColor = isDark ? Colors.white : const Color(0xFF212121);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final dividerColor = isDark ? Colors.white24 : Colors.black12;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profile',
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
            () => authController.isLoading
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
                    onPressed: () => authController.refreshUserData(),
                    tooltip: 'Refresh Profile Data',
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
                  (authController.userData.containsKey('photoURL') &&
                          authController.userData['photoURL'] != null)
                      ? Stack(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor:
                                  isDark ? Colors.grey[700] : Colors.grey[300],
                              backgroundImage: NetworkImage(
                                  authController.userData['photoURL']),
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
                                    // TODO: Implement image picker
                                  },
                                ),
                              ),
                            ),
                          ],
                        )
                      : Stack(
                          children: [
                            CircleAvatar(
                              radius: 50,
                              backgroundColor:
                                  isDark ? Colors.grey[700] : Colors.grey[300],
                              child: Icon(Icons.person,
                                  size: 50,
                                  color: isDark ? Colors.black : Colors.white),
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
                                    // TODO: Implement image picker
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                  const SizedBox(height: 16),
                  // User's name - using displayName or name from Firestore
                  Text(
                    authController.userData.containsKey('displayName')
                        ? authController.userData['displayName'] ?? 'User'
                        : (authController.userData.containsKey('name')
                            ? authController.userData['name'] ?? 'User'
                            : 'User'),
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
                  if (authController.userData.containsKey('userType') &&
                      authController.userData['userType'] != null)
                    Container(
                      margin: const EdgeInsets.only(top: 12.0),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12.0, vertical: 6.0),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .primaryColor
                            .withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        authController.userData['userType'],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),

                  const SizedBox(height: 32),
                  _buildProfileItem(
                      context, Icons.person_outline, 'Edit Profile',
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
                        message:
                            'Failed to open edit profile. Please try again.',
                      );
                    }
                  }),
                  _buildProfileItem(
                      context, Icons.notifications_outlined, 'Notifications',
                      cardColor: cardColor,
                      textColor: textColor,
                      iconColor: iconColor,
                      dividerColor: dividerColor, onTap: () {
                    NavigationService.to.navigateToPage(NotificationsView());
                  }),
                  _buildProfileItem(
                      context, Icons.security_outlined, 'Security',
                      cardColor: cardColor,
                      textColor: textColor,
                      iconColor: iconColor,
                      dividerColor: dividerColor, onTap: () {
                    NavigationService.to.navigateToPage(SecurityView());
                  }),
                  _buildProfileItem(
                      context, Icons.help_outline, 'Help & Support',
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
                    child: LogoutListTile(
                      title: 'Logout',
                      subtitle: 'Sign out of your account',
                      onLogoutSuccess: () {
                        // Optional: Show success message or handle success
                        debugPrint('Logout successful from profile');
                      },
                      onLogoutError: () {
                        // Optional: Handle logout error
                        NavigationUtils.showErrorSnackBar(
                          context,
                          message: 'Failed to logout. Please try again.',
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          )),
    );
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
