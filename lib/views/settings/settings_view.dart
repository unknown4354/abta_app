import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/theme_controller.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/language_controller.dart';
import '../../services/settings_service.dart';
import '../../routes/app_routes.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final settingsService = Get.put(SettingsService());

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'settings'.tr,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            try {
              Navigator.of(context).pop();
            } catch (e) {
              debugPrint('Error navigating back: $e');
            }
          },
        ),
        actions: [
          Obx(() => settingsService.isLoading.value
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => settingsService.refreshData(),
                )),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildThemeSection(context),
              const SizedBox(height: 24),
              _buildAppPreferencesSection(context),
              const SizedBox(height: 24),
              _buildAccountSection(context),
              const SizedBox(height: 24),
              _buildStorageSection(context),
              const SizedBox(height: 24),
              _buildAppSection(context),
              const SizedBox(height: 24),
              _buildLogoutSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThemeSection(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (themeController) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Appearance',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ThemeService.onSurfaceColor,
              ),
            ),
            const SizedBox(height: 16),

            // Theme Mode Selection
            _buildThemeModeCard(context, themeController),

            const SizedBox(height: 16),

            // Auto Theme Time Settings (only show if auto mode is selected)
            Obx(() {
              if (themeController.appThemeMode == AppThemeMode.auto) {
                return Column(
                  children: [
                    _buildAutoThemeTimesCard(context, themeController),
                    const SizedBox(height: 16),
                  ],
                );
              }
              return const SizedBox.shrink();
            }),

            // Theme Transition Toggle
            _buildThemeTransitionCard(context, themeController),
          ],
        );
      },
    );
  }

  Widget _buildAppPreferencesSection(BuildContext context) {
    final settingsService = Get.find<SettingsService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'App Preferences',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: ThemeService.onSurfaceColor,
          ),
        ),
        const SizedBox(height: 16),

        // Sound Effects Toggle
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeService.dividerColor),
          ),
          child: Obx(() => ListTile(
                leading: Icon(
                  Icons.volume_up,
                  color: ThemeService.primaryColor,
                ),
                title: Text(
                  'Sound Effects',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ThemeService.onSurfaceColor,
                  ),
                ),
                subtitle: Text(
                  'Play sounds for button taps and interactions',
                  style: TextStyle(
                    fontSize: 13,
                    color: ThemeService.onSurfaceVariant,
                  ),
                ),
                trailing: Switch(
                  value: settingsService.soundEffectsEnabled.value,
                  onChanged: settingsService.toggleSoundEffects,
                  activeColor: ThemeService.primaryColor,
                ),
              )),
        ),

        // Haptic Feedback Toggle
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeService.dividerColor),
          ),
          child: Obx(() => ListTile(
                leading: Icon(
                  Icons.vibration,
                  color: ThemeService.primaryColor,
                ),
                title: Text(
                  'Haptic Feedback',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ThemeService.onSurfaceColor,
                  ),
                ),
                subtitle: Text(
                  'Feel vibrations for button taps',
                  style: TextStyle(
                    fontSize: 13,
                    color: ThemeService.onSurfaceVariant,
                  ),
                ),
                trailing: Switch(
                  value: settingsService.hapticFeedbackEnabled.value,
                  onChanged: settingsService.toggleHapticFeedback,
                  activeColor: ThemeService.primaryColor,
                ),
              )),
        ),

        // Auto Update Toggle
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeService.dividerColor),
          ),
          child: Obx(() => ListTile(
                leading: Icon(
                  Icons.system_update,
                  color: ThemeService.primaryColor,
                ),
                title: Text(
                  'Auto Update',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ThemeService.onSurfaceColor,
                  ),
                ),
                subtitle: Text(
                  'Automatically download app updates',
                  style: TextStyle(
                    fontSize: 13,
                    color: ThemeService.onSurfaceVariant,
                  ),
                ),
                trailing: Switch(
                  value: settingsService.autoUpdateEnabled.value,
                  onChanged: settingsService.toggleAutoUpdate,
                  activeColor: ThemeService.primaryColor,
                ),
              )),
        ),

        // Background Refresh Toggle
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeService.dividerColor),
          ),
          child: Obx(() => ListTile(
                leading: Icon(
                  Icons.refresh,
                  color: ThemeService.primaryColor,
                ),
                title: Text(
                  'Background Refresh',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ThemeService.onSurfaceColor,
                  ),
                ),
                subtitle: Text(
                  'Refresh content when app is in background',
                  style: TextStyle(
                    fontSize: 13,
                    color: ThemeService.onSurfaceVariant,
                  ),
                ),
                trailing: Switch(
                  value: settingsService.backgroundRefreshEnabled.value,
                  onChanged: settingsService.toggleBackgroundRefresh,
                  activeColor: ThemeService.primaryColor,
                ),
              )),
        ),

        // Data Usage Mode
        Container(
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeService.dividerColor),
          ),
          child: Obx(() => ListTile(
                leading: Icon(
                  Icons.data_usage,
                  color: ThemeService.primaryColor,
                ),
                title: Text(
                  'Data Usage',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ThemeService.onSurfaceColor,
                  ),
                ),
                subtitle: Text(
                  settingsService.dataUsageMode.value == 'smart'
                      ? 'Smart mode (recommended)'
                      : settingsService.dataUsageMode.value == 'wifi_only'
                          ? 'Wi-Fi only'
                          : 'Always allow',
                  style: TextStyle(
                    fontSize: 13,
                    color: ThemeService.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showDataUsageModeDialog(settingsService),
              )),
        ),
      ],
    );
  }

  Widget _buildStorageSection(BuildContext context) {
    final settingsService = Get.find<SettingsService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Storage & Data',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: ThemeService.onSurfaceColor,
          ),
        ),
        const SizedBox(height: 16),

        // Storage Usage Card
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeService.dividerColor),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.storage,
                      color: ThemeService.primaryColor,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Storage Usage',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: ThemeService.onSurfaceColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Obx(() => Text(
                      settingsService.storageInfo,
                      style: TextStyle(
                        fontSize: 14,
                        color: ThemeService.onSurfaceVariant,
                      ),
                    )),
                const SizedBox(height: 8),
                Obx(() => LinearProgressIndicator(
                      value: settingsService.storageUsed.value /
                          settingsService.storageAvailable.value,
                      backgroundColor:
                          ThemeService.onSurfaceVariant.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        ThemeService.primaryColor,
                      ),
                    )),
              ],
            ),
          ),
        ),

        // Clear Cache Button
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeService.dividerColor),
          ),
          child: Obx(() => ListTile(
                leading: Icon(
                  Icons.cleaning_services,
                  color: ThemeService.primaryColor,
                ),
                title: Text(
                  'Clear Cache',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ThemeService.onSurfaceColor,
                  ),
                ),
                subtitle: Text(
                  'Cache size: ${settingsService.cacheSizeString}',
                  style: TextStyle(
                    fontSize: 13,
                    color: ThemeService.onSurfaceVariant,
                  ),
                ),
                trailing: settingsService.isLoading.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: settingsService.isLoading.value
                    ? null
                    : () => _showClearCacheDialog(settingsService),
              )),
        ),

        // Clear All Data Button
        Container(
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeService.dividerColor),
          ),
          child: ListTile(
            leading: Icon(
              Icons.delete_sweep,
              color: Colors.orange.shade700,
            ),
            title: Text(
              'Clear All Data',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.orange.shade700,
              ),
            ),
            subtitle: Text(
              'Reset app to default state',
              style: TextStyle(
                fontSize: 13,
                color: ThemeService.onSurfaceVariant,
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showClearAllDataDialog(settingsService),
          ),
        ),
      ],
    );
  }

  Widget _buildThemeModeCard(
      BuildContext context, ThemeController themeController) {
    return Container(
      decoration: BoxDecoration(
        color: ThemeService.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ThemeService.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.palette_outlined,
                  color: ThemeService.primaryColor,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theme',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: ThemeService.onSurfaceColor,
                      ),
                    ),
                    Obx(() => Text(
                          themeController.currentThemeDescription,
                          style: TextStyle(
                            fontSize: 13,
                            color: ThemeService.onSurfaceVariant,
                          ),
                        )),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...themeController.themeOptions.map((option) {
            return Obx(() {
              final isSelected = themeController.appThemeMode == option['mode'];
              return ListTile(
                leading: Icon(
                  option['icon'],
                  color: isSelected
                      ? ThemeService.primaryColor
                      : ThemeService.onSurfaceVariant,
                ),
                title: Text(
                  option['title'],
                  style: TextStyle(
                    color: isSelected
                        ? ThemeService.primaryColor
                        : ThemeService.onSurfaceColor,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  option['subtitle'],
                  style: TextStyle(
                    color: ThemeService.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                trailing: isSelected
                    ? Icon(
                        Icons.check_circle,
                        color: ThemeService.primaryColor,
                      )
                    : null,
                onTap: () {
                  themeController.setAppThemeMode(option['mode']);
                },
              );
            });
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildAutoThemeTimesCard(
      BuildContext context, ThemeController themeController) {
    return Container(
      decoration: BoxDecoration(
        color: ThemeService.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ThemeService.dividerColor),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.schedule,
              color: ThemeService.primaryColor,
            ),
            title: Text(
              'Auto Theme Schedule',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: ThemeService.onSurfaceColor,
              ),
            ),
            subtitle: Text(
              'Set when dark theme should be active',
              style: TextStyle(
                fontSize: 13,
                color: ThemeService.onSurfaceVariant,
              ),
            ),
          ),
          const Divider(height: 1),
          Obx(() => ListTile(
                leading: Icon(
                  Icons.dark_mode,
                  color: ThemeService.onSurfaceVariant,
                ),
                title: const Text('Dark theme starts'),
                subtitle: Text(
                  _formatTime(themeController.autoThemeStartTime),
                  style: TextStyle(
                    color: ThemeService.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showTimePicker(
                  context,
                  themeController.autoThemeStartTime,
                  (time) => themeController.setAutoThemeTimes(
                    startTime: time,
                    endTime: themeController.autoThemeEndTime,
                  ),
                  'Select dark theme start time',
                ),
              )),
          const Divider(height: 1),
          Obx(() => ListTile(
                leading: Icon(
                  Icons.light_mode,
                  color: ThemeService.onSurfaceVariant,
                ),
                title: const Text('Light theme starts'),
                subtitle: Text(
                  _formatTime(themeController.autoThemeEndTime),
                  style: TextStyle(
                    color: ThemeService.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showTimePicker(
                  context,
                  themeController.autoThemeEndTime,
                  (time) => themeController.setAutoThemeTimes(
                    startTime: themeController.autoThemeStartTime,
                    endTime: time,
                  ),
                  'Select light theme start time',
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildThemeTransitionCard(
      BuildContext context, ThemeController themeController) {
    return Container(
      decoration: BoxDecoration(
        color: ThemeService.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ThemeService.dividerColor),
      ),
      child: Obx(() => ListTile(
            leading: Icon(
              Icons.animation,
              color: ThemeService.primaryColor,
            ),
            title: Text(
              'Smooth Transitions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: ThemeService.onSurfaceColor,
              ),
            ),
            subtitle: Text(
              'Animate theme changes',
              style: TextStyle(
                fontSize: 13,
                color: ThemeService.onSurfaceVariant,
              ),
            ),
            trailing: Switch(
              value: themeController.themeTransitionEnabled,
              onChanged: themeController.setThemeTransitionEnabled,
              activeColor: ThemeService.primaryColor,
            ),
          )),
    );
  }

  Widget _buildAccountSection(BuildContext context) {
    final settingsService = Get.find<SettingsService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account Settings',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: ThemeService.onSurfaceColor,
          ),
        ),
        const SizedBox(height: 16),
        _buildSettingsItem(
          Icons.person_outline,
          'Account Information',
          onTap: () => settingsService.navigateToProfile(),
        ),
        _buildSettingsItem(
          Icons.lock_outline,
          'Privacy & Security',
          onTap: () => settingsService.navigateToProfile(),
        ),
        _buildSettingsItem(
          Icons.notifications_outlined,
          'Notifications',
          onTap: () => settingsService.navigateToProfile(),
        ),
        _buildLanguageSettingItem(),
      ],
    );
  }

  Widget _buildAppSection(BuildContext context) {
    final settingsService = Get.find<SettingsService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'App Settings',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: ThemeService.onSurfaceColor,
          ),
        ),
        const SizedBox(height: 16),
        _buildSettingsItem(
          Icons.help_outline,
          'Help & Support',
          onTap: () => settingsService.navigateToHelp(),
        ),
        _buildSettingsItem(
          Icons.info_outline,
          'About',
          onTap: () => settingsService.navigateToAbout(),
        ),
        _buildSettingsItem(
          Icons.feedback_outlined,
          'Send Feedback',
          onTap: () => settingsService.sendFeedback(),
        ),
        _buildSettingsItem(
          Icons.star_outline,
          'Rate App',
          onTap: () => settingsService.rateApp(),
        ),
        _buildSettingsItem(
          Icons.share_outlined,
          'Share App',
          onTap: () => settingsService.shareApp(),
        ),
        _buildSettingsItem(
          Icons.system_update,
          'Check for Updates',
          onTap: () => settingsService.checkForUpdates(),
        ),
      ],
    );
  }

  Widget _buildLogoutSection(BuildContext context) {
    final settingsService = Get.find<SettingsService>();
    return _buildSettingsItem(
      Icons.logout,
      'Logout',
      isLogout: true,
      onTap: () => _showLogoutDialog(settingsService),
    );
  }

  Widget _buildLanguageSettingItem() {
    return GetBuilder<LanguageController>(
      builder: (controller) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: ThemeService.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeService.dividerColor),
          ),
          child: ListTile(
            leading: Icon(
              Icons.language,
              color: ThemeService.iconColor,
            ),
            title: Text(
              'language'.tr,
              style: TextStyle(
                color: ThemeService.onSurfaceColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Obx(() => Text(
                  controller.currentLanguageNativeName,
                  style: TextStyle(
                    color: ThemeService.primaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                )),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showLanguageSelectionDialog(),
          ),
        );
      },
    );
  }

  Widget _buildSettingsItem(
    IconData icon,
    String title, {
    bool isLogout = false,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: ThemeService.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ThemeService.dividerColor),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isLogout ? Colors.red : ThemeService.iconColor,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isLogout ? Colors.red : ThemeService.onSurfaceColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing:
            trailing ?? (isLogout ? null : const Icon(Icons.chevron_right)),
        onTap: onTap,
      ),
    );
  }

  // Dialog functions
  void _showDataUsageModeDialog(SettingsService settingsService) {
    Get.dialog(
      AlertDialog(
        title: Text(
          'Data Usage Mode',
          style: TextStyle(color: ThemeService.onSurfaceColor),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() => RadioListTile<String>(
                  title: const Text('Smart (Recommended)'),
                  subtitle: const Text('Optimize data usage automatically'),
                  value: 'smart',
                  groupValue: settingsService.dataUsageMode.value,
                  onChanged: (value) {
                    if (value != null) {
                      settingsService.setDataUsageMode(value);
                      Get.back();
                    }
                  },
                )),
            Obx(() => RadioListTile<String>(
                  title: const Text('Wi-Fi Only'),
                  subtitle: const Text('Use data only on Wi-Fi'),
                  value: 'wifi_only',
                  groupValue: settingsService.dataUsageMode.value,
                  onChanged: (value) {
                    if (value != null) {
                      settingsService.setDataUsageMode(value);
                      Get.back();
                    }
                  },
                )),
            Obx(() => RadioListTile<String>(
                  title: const Text('Always Allow'),
                  subtitle: const Text('Use cellular data freely'),
                  value: 'always',
                  groupValue: settingsService.dataUsageMode.value,
                  onChanged: (value) {
                    if (value != null) {
                      settingsService.setDataUsageMode(value);
                      Get.back();
                    }
                  },
                )),
          ],
        ),
        backgroundColor: ThemeService.surfaceColor,
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(color: ThemeService.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog(SettingsService settingsService) {
    Get.dialog(
      AlertDialog(
        title: Text(
          'Clear Cache',
          style: TextStyle(color: ThemeService.onSurfaceColor),
        ),
        content: Text(
          'This will clear ${settingsService.cacheSizeString} of cached data. The app may take longer to load content after clearing cache.',
          style: TextStyle(color: ThemeService.onSurfaceColor),
        ),
        backgroundColor: ThemeService.surfaceColor,
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(color: ThemeService.onSurfaceVariant),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              settingsService.clearCache();
            },
            child: const Text(
              'Clear Cache',
              style: TextStyle(color: Colors.orange),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearAllDataDialog(SettingsService settingsService) {
    Get.dialog(
      AlertDialog(
        title: Text(
          'Clear All Data',
          style: TextStyle(color: Colors.red.shade700),
        ),
        content: Text(
          'This will reset the app to its default state. All your preferences and cached data will be lost. This action cannot be undone.',
          style: TextStyle(color: ThemeService.onSurfaceColor),
        ),
        backgroundColor: ThemeService.surfaceColor,
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(color: ThemeService.onSurfaceVariant),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              settingsService.clearAllData();
            },
            child: Text(
              'Clear All Data',
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(SettingsService settingsService) {
    Get.dialog(
      AlertDialog(
        title: Text(
          'Logout',
          style: TextStyle(color: ThemeService.onSurfaceColor),
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: TextStyle(color: ThemeService.onSurfaceColor),
        ),
        backgroundColor: ThemeService.surfaceColor,
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(color: ThemeService.onSurfaceVariant),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              settingsService.logout();
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showTimePicker(
    BuildContext context,
    TimeOfDay initialTime,
    Function(TimeOfDay) onTimeSelected,
    String title,
  ) async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: initialTime,
      helpText: title,
      builder: (context, child) {
        return Theme(
          data: ThemeService.currentTheme,
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      onTimeSelected(pickedTime);
    }
  }

  void _showLanguageSelectionDialog() {
    final languageController = Get.find<LanguageController>();

    Get.dialog(
      AlertDialog(
        title: Text(
          'select_language'.tr,
          style: TextStyle(
            color: ThemeService.onSurfaceColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'choose_your_language'.tr,
                style: TextStyle(
                  color: ThemeService.onSurfaceVariant,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 400),
                child: SingleChildScrollView(
                  child: Column(
                    children:
                        languageController.supportedLanguages.map((language) {
                      return Obx(() {
                        final isSelected =
                            languageController.currentLanguageCode.value ==
                                language.code;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? ThemeService.primaryColor.withOpacity(0.1)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? ThemeService.primaryColor
                                  : ThemeService.dividerColor,
                            ),
                          ),
                          child: ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              backgroundColor: isSelected
                                  ? ThemeService.primaryColor
                                  : ThemeService.surfaceVariant,
                              radius: 16,
                              child: Text(
                                language.name.substring(0, 1).toUpperCase(),
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : ThemeService.onSurfaceVariant,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            title: Text(
                              language.name,
                              style: TextStyle(
                                color: isSelected
                                    ? ThemeService.primaryColor
                                    : ThemeService.onSurfaceColor,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              language.nativeName,
                              style: TextStyle(
                                color: ThemeService.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                            trailing: isSelected
                                ? Icon(
                                    Icons.check_circle,
                                    color: ThemeService.primaryColor,
                                    size: 20,
                                  )
                                : null,
                            onTap: () {
                              if (!isSelected) {
                                languageController
                                    .changeLanguageByModel(language);
                                Get.back();
                              }
                            },
                          ),
                        );
                      });
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        backgroundColor: ThemeService.surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'cancel'.tr,
              style: TextStyle(color: ThemeService.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
