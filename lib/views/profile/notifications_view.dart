import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/profile_service.dart';
import '../../utils/navigation_utils.dart';

class NotificationsView extends StatelessWidget {
  NotificationsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final profileService = Get.find<ProfileService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF212121);
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => NavigationUtils.pop(context),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notification Preferences',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 24),
              _buildNotificationTile(
                title: 'Push Notifications',
                subtitle: 'Receive push notifications for important updates',
                icon: Icons.notifications_outlined,
                value: profileService.pushNotifications,
                onChanged: (value) =>
                    profileService.toggleNotification('push', value),
                textColor: textColor,
                subtitleColor: subtitleColor!,
              ),
              const Divider(),
              _buildNotificationTile(
                title: 'Email Notifications',
                subtitle: 'Receive email notifications for account activities',
                icon: Icons.email_outlined,
                value: profileService.emailNotifications,
                onChanged: (value) =>
                    profileService.toggleNotification('email', value),
                textColor: textColor,
                subtitleColor: subtitleColor,
              ),
              const Divider(),
              _buildNotificationTile(
                title: 'SMS Notifications',
                subtitle: 'Receive SMS alerts for critical updates',
                icon: Icons.message_outlined,
                value: profileService.smsNotifications,
                onChanged: (value) =>
                    profileService.toggleNotification('sms', value),
                textColor: textColor,
                subtitleColor: subtitleColor,
              ),
              const Divider(),
              _buildNotificationTile(
                title: 'Marketing Emails',
                subtitle: 'Receive promotional emails and offers',
                icon: Icons.campaign_outlined,
                value: profileService.marketingEmails,
                onChanged: (value) =>
                    profileService.toggleNotification('marketing', value),
                textColor: textColor,
                subtitleColor: subtitleColor,
              ),
              const SizedBox(height: 32),
              Text(
                'Note: You can change these settings at any time.',
                style: TextStyle(
                  fontSize: 14,
                  color: subtitleColor,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required RxBool value,
    required Function(bool) onChanged,
    required Color textColor,
    required Color subtitleColor,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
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
    );
  }
}
