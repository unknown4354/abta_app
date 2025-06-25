import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller_firebase.dart';
import '../../services/profile_service.dart';
import '../../utils/navigation_utils.dart';
import 'login_activity_view.dart';
import 'connected_devices_view.dart';

class SecurityView extends StatelessWidget {
  SecurityView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthControllerFirebase>();
    final profileService = Get.find<ProfileService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF212121);
    final iconColor = isDark ? Colors.white : const Color(0xFF212121);
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final dividerColor = isDark ? Colors.white24 : Colors.black12;
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Security',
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
          onPressed: () => NavigationUtils.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Security Settings',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.white24 : Colors.black12,
                  ),
                ),
                child: ListTile(
                  onTap: () {
                    NavigationUtils.showDialog(
                      context: context,
                      builder: (context) => _buildChangePasswordDialog(
                          context, textColor, profileService),
                    );
                  },
                  leading: Icon(Icons.lock_outline, color: textColor),
                  title: Text(
                    'Change Password',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                  subtitle: Text(
                    'Update your password regularly for better security',
                    style: TextStyle(
                      fontSize: 14,
                      color: subtitleColor,
                    ),
                  ),
                  trailing: Icon(Icons.chevron_right, color: textColor),
                ),
              ),
              const SizedBox(height: 16),
              _buildSecurityTile(
                title: 'Biometric Authentication',
                subtitle: 'Use fingerprint or face ID to login',
                icon: Icons.fingerprint,
                value: profileService.biometricEnabled,
                onChanged: profileService.toggleBiometric,
                textColor: textColor,
                subtitleColor: subtitleColor!,
                cardColor: cardColor,
                isDark: isDark,
              ),
              const SizedBox(height: 16),
              _buildSecurityTile(
                title: 'Two-Factor Authentication',
                subtitle: 'Add an extra layer of security to your account',
                icon: Icons.security,
                value: profileService.twoFactorEnabled,
                onChanged: profileService.toggleTwoFactor,
                textColor: textColor,
                subtitleColor: subtitleColor,
                cardColor: cardColor,
                isDark: isDark,
              ),
              const SizedBox(height: 32),
              Text(
                'Last login: Today at 10:30 AM',
                style: TextStyle(
                  fontSize: 14,
                  color: subtitleColor,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 24),
              _buildSecurityItem(
                context,
                'Login Activity',
                'View your recent login history',
                Icons.history_outlined,
                cardColor: cardColor,
                textColor: textColor,
                iconColor: iconColor,
                dividerColor: dividerColor,
                onTap: () {
                  Get.to(() => const LoginActivityView());
                },
              ),
              _buildSecurityItem(
                context,
                'Connected Devices',
                'Manage devices connected to your account',
                Icons.devices_outlined,
                cardColor: cardColor,
                textColor: textColor,
                iconColor: iconColor,
                dividerColor: dividerColor,
                onTap: () {
                  Get.to(() => const ConnectedDevicesView());
                },
              ),
              const SizedBox(height: 24),
              _buildSecurityItem(
                context,
                'Delete Account',
                'Permanently delete your account',
                Icons.delete_outline,
                cardColor: cardColor,
                textColor: Colors.red,
                iconColor: Colors.red,
                dividerColor: dividerColor,
                onTap: () {
                  _showDeleteAccountDialog(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecurityItem(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon, {
    required Color cardColor,
    required Color textColor,
    required Color iconColor,
    required Color dividerColor,
    Widget? trailing,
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
        leading: Icon(icon, color: iconColor),
        title: Text(
          title,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: textColor.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
        trailing: trailing ?? Icon(Icons.chevron_right, color: iconColor),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSecurityTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required RxBool value,
    required Function(bool) onChanged,
    required Color textColor,
    required Color subtitleColor,
    required Color cardColor,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white24 : Colors.black12,
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: textColor),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: subtitleColor,
          ),
        ),
        trailing: Obx(
          () => Switch(
            value: value.value,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Widget _buildChangePasswordDialog(
      BuildContext context, Color textColor, ProfileService profileService) {
    final _currentPasswordController = TextEditingController();
    final _newPasswordController = TextEditingController();
    final _confirmPasswordController = TextEditingController();

    return AlertDialog(
      title: Text('change_password'.tr, style: TextStyle(color: textColor)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _currentPasswordController,
              decoration: InputDecoration(
                labelText: 'current_password'.tr,
                border: const OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _newPasswordController,
              decoration: InputDecoration(
                labelText: 'new_password'.tr,
                border: const OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmPasswordController,
              decoration: InputDecoration(
                labelText: 'confirm_new_password'.tr,
                border: const OutlineInputBorder(),
              ),
              obscureText: true,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => NavigationUtils.pop(context),
          child: Text('cancel'.tr),
        ),
        Obx(() => ElevatedButton(
              onPressed: profileService.isLoading.value
                  ? null
                  : () async {
                      try {
                        if (_currentPasswordController.text.isEmpty ||
                            _newPasswordController.text.isEmpty ||
                            _confirmPasswordController.text.isEmpty) {
                          NavigationUtils.showErrorSnackBar(
                            context,
                            message: 'Please fill all fields',
                          );
                          return;
                        }

                        if (_newPasswordController.text !=
                            _confirmPasswordController.text) {
                          NavigationUtils.showErrorSnackBar(
                            context,
                            message: 'Passwords do not match',
                          );
                          return;
                        }

                        await profileService.changePassword(
                          currentPassword: _currentPasswordController.text,
                          newPassword: _newPasswordController.text,
                        );

                        NavigationUtils.pop(context);
                        NavigationUtils.showSuccessSnackBar(
                          context,
                          message: 'Password changed successfully',
                        );
                      } catch (e) {
                        NavigationUtils.showErrorSnackBar(
                          context,
                          message: e.toString(),
                        );
                      }
                    },
              child: profileService.isLoading.value
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text('change_password'.tr),
            )),
      ],
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final profileService = Get.find<ProfileService>();

    NavigationUtils.showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('delete_account'.tr),
        content: const Text(
          'Are you sure you want to permanently delete your account? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => NavigationUtils.pop(context),
            child: Text('cancel'.tr),
          ),
          Obx(() => TextButton(
                onPressed: profileService.isLoading.value
                    ? null
                    : () async {
                        try {
                          await profileService.deleteAccount();
                          NavigationUtils.pop(context);
                          NavigationUtils.showSuccessSnackBar(
                            context,
                            message: 'Account deleted successfully',
                          );
                        } catch (e) {
                          NavigationUtils.showErrorSnackBar(
                            context,
                            message: e.toString(),
                          );
                        }
                      },
                child: profileService.isLoading.value
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.red,
                          strokeWidth: 2,
                        ),
                      )
                    : Text('delete'.tr,
                        style: const TextStyle(color: Colors.red)),
              )),
        ],
      ),
    );
  }
}
