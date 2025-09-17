import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'dart:typed_data';
import '../../controllers/auth_controller_firebase.dart';
import '../../routes/app_routes.dart';

import '../../models/user_type.dart';
import '../../services/navigation_service.dart';
import '../../services/profile_service.dart';
import '../../utils/navigation_utils.dart';
import '../../widgets/user_friendly_card.dart';
import '../../widgets/simple_ui_components.dart';

import 'edit_profile_view.dart';
import 'notifications_view.dart';
import 'security_view.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthControllerFirebase>();
    final profileService = Get.put(ProfileService());
    final theme = Theme.of(context);

    // Verify services are available and debug user data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!profileService.servicesAvailable) {
        debugPrint(
            'Missing profile services: ${profileService.missingServices}');
      }
      debugPrint('Current user data: ${authController.userData}');
      debugPrint('Address value: "${authController.userData['address']}"');
    });

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Modern App Bar with Profile Header
          SliverAppBar(
            expandedHeight: 300,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: theme.colorScheme.surface,
            foregroundColor: theme.colorScheme.onSurface,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      theme.colorScheme.primary.withOpacity(0.1),
                      theme.colorScheme.surface,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      const SizedBox(height: 80), // Space for app bar
                      Flexible(
                        child: _buildProfileHeader(
                            context, authController, profileService),
                      ),
                      const SizedBox(height: 20), // Bottom padding
                    ],
                  ),
                ),
              ),
            ),
            leading: IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () => NavigationUtils.pop(context),
            ),
            actions: [
              Obx(() => profileService.isLoading.value
                  ? Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0),
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.0),
                    )
                  : IconButton(
                      icon: Icon(Icons.refresh),
                      onPressed: () => profileService.refreshProfile(),
                      tooltip: 'Refresh profile data',
                    )),
            ],
          ),

          // Profile Content
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Quick Stats Section
                _buildQuickStats(context, authController),
                const SizedBox(height: 24),

                // Profile Actions Section
                _buildProfileActions(context),
                const SizedBox(height: 24),

                // Settings Section
                _buildSettingsSection(context),
                const SizedBox(height: 24),

                // Account Section
                _buildAccountSection(context, authController),
                // Bottom safe area padding
                SizedBox(height: MediaQuery.of(context).padding.bottom + 100),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context,
      AuthControllerFirebase authController, ProfileService profileService) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Profile Picture with Camera Button (Smaller)
        Obx(() => Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.shadow.withOpacity(0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 50, // Reduced from 60 to 50
                    backgroundColor: theme.colorScheme.primaryContainer,
                    backgroundImage: profileService
                            .profileImageUrl.value.isNotEmpty
                        ? profileService.profileImageUrl.value
                                .startsWith('data:')
                            ? MemoryImage(_decodeBase64Image(
                                profileService.profileImageUrl.value))
                            : NetworkImage(profileService.profileImageUrl.value)
                                as ImageProvider
                        : null,
                    child: profileService.profileImageUrl.value.isEmpty
                        ? Icon(
                            Icons.person,
                            size: 50, // Reduced from 60 to 50
                            color: theme.colorScheme.onPrimaryContainer,
                          )
                        : null,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 40, // Reduced from 48 to 40
                    height: 40,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: theme.colorScheme.shadow.withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.camera_alt,
                          color: Colors.white, size: 18), // Reduced icon size
                      onPressed: () =>
                          profileService.showImagePickerOptions(context),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            )),

        const SizedBox(height: 12), // Reduced from 16 to 12

        // User Name
        Text(
          authController.userData.containsKey('displayName')
              ? authController.userData['displayName'] ?? 'User'
              : (authController.userData.containsKey('name')
                  ? authController.userData['name'] ?? 'User'
                  : 'User'),
          style: theme.textTheme.titleLarge?.copyWith(
            // Changed from headlineSmall to titleLarge
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),

        const SizedBox(height: 6), // Reduced from 8 to 6

        // User Roles (More compact)
        if (authController.isAuthenticated)
          Wrap(
            spacing: 6, // Reduced from 8 to 6
            runSpacing: 6, // Reduced from 8 to 6
            children: authController.getUserRoles().map((roleString) {
              UserType role = _parseUserRole(roleString);
              Color roleColor = _getRoleColor(role);

              return Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6), // Reduced padding
                decoration: BoxDecoration(
                  color: roleColor.withOpacity(0.1),
                  borderRadius:
                      BorderRadius.circular(16), // Reduced from 20 to 16
                  border: Border.all(
                    color: roleColor.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getRoleIcon(role),
                      size: 14, // Reduced from 16 to 14
                      color: roleColor,
                    ),
                    const SizedBox(width: 4), // Reduced from 6 to 4
                    Text(
                      role.displayName,
                      style: TextStyle(
                        fontSize: 12, // Reduced from 14 to 12
                        fontWeight: FontWeight.w600,
                        color: roleColor,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildQuickStats(
      BuildContext context, AuthControllerFirebase authController) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      shadowColor: theme.colorScheme.shadow.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.account_circle_outlined,
                    size: 24,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  'Account Details',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Stats
            _buildStatItem(
              context,
              Icons.email_outlined,
              'Email',
              authController.userData['email'] ?? 'Not provided',
              theme.colorScheme.secondary,
            ),

            const SizedBox(height: 16),

            _buildStatItem(
              context,
              Icons.phone_outlined,
              'Phone',
              authController.userData['phone'] ??
                  authController.userData['phoneNumber'] ??
                  'Not provided',
              theme.colorScheme.tertiary,
            ),

            const SizedBox(height: 16),

            _buildStatItem(
              context,
              Icons.location_on_outlined,
              'Address',
              _getDisplayAddress(authController.userData),
              theme.colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, IconData icon, String title,
      String value, Color color) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Profile Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        SimpleActionCard(
          title: 'Edit Profile',
          description: 'Update your personal information',
          icon: Icons.edit_outlined,
          onTap: () {
            try {
              Get.to(() => EditProfileView());
            } catch (e) {
              NavigationUtils.showErrorSnackBar(
                context,
                message: 'Failed to open edit profile',
              );
            }
          },
        ),
        const SizedBox(height: 12),
        SimpleActionCard(
          title: 'My Favorites',
          description: 'View and manage your liked profiles',
          icon: Icons.favorite_outlined,
          onTap: () {
            try {
              Get.toNamed(AppRoutes.FAVORITES);
            } catch (e) {
              NavigationUtils.showErrorSnackBar(
                context,
                message: 'Failed to open favorites',
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildSettingsSection(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Settings',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ActionCard(
          title: 'Notifications',
          subtitle: 'Manage notification preferences',
          icon: Icons.notifications_outlined,
          iconColor: theme.colorScheme.secondary,
          onTap: () => Get.to(() => NotificationsView()),
        ),
        const SizedBox(height: 12),
        ActionCard(
          title: 'Security',
          subtitle: 'Password and security settings',
          icon: Icons.security_outlined,
          iconColor: theme.colorScheme.tertiary,
          onTap: () => Get.to(() => SecurityView()),
        ),
        const SizedBox(height: 12),
        ActionCard(
          title: 'Help & Support',
          subtitle: 'Get help and send feedback',
          icon: Icons.help_outline,
          iconColor: theme.colorScheme.primary,
          onTap: () => NavigationService.to.toHelp(),
        ),
      ],
    );
  }

  Widget _buildAccountSection(
      BuildContext context, AuthControllerFirebase authController) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Logout Card
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.errorContainer.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.error.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.logout,
                color: theme.colorScheme.error,
                size: 24,
              ),
            ),
            title: Text(
              'Logout',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              'Sign out of your account',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            onTap: () async {
              // Show confirmation dialog
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Confirm Logout'),
                  content: Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.error,
                        foregroundColor: Colors.white,
                      ),
                      child: Text('Logout'),
                    ),
                  ],
                ),
              );

              if (shouldLogout == true) {
                try {
                  await authController.logout();
                } catch (e) {
                  NavigationUtils.showErrorSnackBar(
                    context,
                    message: 'Failed to logout',
                  );
                }
              }
            },
          ),
        ),
      ],
    );
  }

  // Helper methods
  Uint8List _decodeBase64Image(String base64String) {
    final base64Data = base64String.split(',').last;
    return base64Decode(base64Data);
  }

  String _getDisplayAddress(Map<String, dynamic> userData) {
    // Get user's primary type/roles to determine which address to show
    final userType = userData['userType']?.toString() ?? '';
    final selectedRoles = userData['selectedRoles'] as List<dynamic>? ?? [];

    // For drivers, prioritize home address; for business roles, prioritize business address
    final bool isDriverPrimary = userType.contains('driver') ||
        selectedRoles.contains('UserType.driver');
    final bool hasBusinessRoles = selectedRoles.any((role) =>
        role.toString().contains('fleetOwner') ||
        role.toString().contains('broker') ||
        role.toString().contains('transporter'));

    List<String?> addressPriority = [];

    if (isDriverPrimary && !hasBusinessRoles) {
      // Pure driver - show home address
      addressPriority = [
        userData['homeAddress']?.toString().trim(),
        userData['address']?.toString().trim(),
      ];
    } else if (hasBusinessRoles && !isDriverPrimary) {
      // Pure business roles - show business address
      addressPriority = [
        userData['businessAddress']?.toString().trim(),
        userData['address']?.toString().trim(),
      ];
    } else {
      // Mixed roles - show both or most relevant
      final homeAddr = userData['homeAddress']?.toString().trim();
      final businessAddr = userData['businessAddress']?.toString().trim();

      if ((homeAddr?.isNotEmpty ?? false) &&
          (businessAddr?.isNotEmpty ?? false)) {
        // Both exist - show business for business context
        return '$businessAddr (Business)';
      } else {
        // Show whichever exists
        addressPriority = [
          businessAddr,
          homeAddr,
          userData['address']?.toString().trim(),
        ];
      }
    }

    // Find the first non-empty address
    for (final address in addressPriority) {
      if (address != null && address.isNotEmpty) {
        return address;
      }
    }

    // If no address found, return appropriate message
    return 'Address not provided';
  }

  UserType _parseUserRole(String roleString) {
    // Handle both "UserType.driver" and "driver" formats
    final cleanRole = roleString.replaceFirst('UserType.', '');

    switch (cleanRole) {
      case 'driver':
        return UserType.driver;
      case 'fleetOwner':
        return UserType.fleetOwner;
      case 'broker':
        return UserType.broker;
      case 'transporter':
        return UserType.transporter;
      default:
        // Log the unrecognized role for debugging
        debugPrint(
            '⚠️ Unrecognized role format: "$roleString" (cleaned: "$cleanRole")');
        return UserType.driver;
    }
  }

  Color _getRoleColor(UserType role) {
    switch (role) {
      case UserType.driver:
        return const Color(0xFFEA580C);
      case UserType.fleetOwner:
        return const Color(0xFF2563EB);
      case UserType.broker:
        return const Color(0xFF0D9488);
      case UserType.transporter:
        return const Color(0xFF7C3AED);
    }
  }

  IconData _getRoleIcon(UserType role) {
    switch (role) {
      case UserType.driver:
        return Icons.drive_eta;
      case UserType.fleetOwner:
        return Icons.business;
      case UserType.broker:
        return Icons.badge;
      case UserType.transporter:
        return Icons.local_shipping;
    }
  }
}
