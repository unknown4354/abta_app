import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/theme_controller.dart';
import '../../utils/navigation_utils.dart';

class ConnectedDevicesView extends StatelessWidget {
  const ConnectedDevicesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(() {
      final isDark = themeController.isDarkMode;
      final backgroundColor = isDark ? const Color(0xFF121212) : Colors.white;
      final textColor = isDark ? Colors.white : Colors.black87;
      final cardColor =
          isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5);
      final subtitleColor = isDark ? Colors.white70 : Colors.black54;

      return Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          title: Text(
            'Connected Devices',
            style: TextStyle(color: textColor),
          ),
          backgroundColor: backgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: textColor),
            onPressed: () => NavigationUtils.pop(context),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Manage Your Devices',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Remove devices you no longer use to keep your account secure',
                style: TextStyle(
                  fontSize: 14,
                  color: subtitleColor,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: [
                    _buildDeviceItem(
                      context,
                      'This Device',
                      'Android Phone',
                      'Last active: Now',
                      Icons.smartphone,
                      Colors.green,
                      cardColor,
                      textColor,
                      subtitleColor,
                      isCurrentDevice: true,
                    ),
                    _buildDeviceItem(
                      context,
                      'Chrome Browser',
                      'Windows Desktop',
                      'Last active: 2 hours ago',
                      Icons.computer,
                      Colors.orange,
                      cardColor,
                      textColor,
                      subtitleColor,
                    ),
                    _buildDeviceItem(
                      context,
                      'Samsung Galaxy',
                      'Android Phone',
                      'Last active: 3 days ago',
                      Icons.smartphone,
                      Colors.grey,
                      cardColor,
                      textColor,
                      subtitleColor,
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Security Notice',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Regularly review and remove devices you don\'t recognize to protect your account.',
                      style: TextStyle(
                        fontSize: 14,
                        color: subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildDeviceItem(
    BuildContext context,
    String deviceName,
    String deviceType,
    String lastActive,
    IconData icon,
    Color statusColor,
    Color cardColor,
    Color textColor,
    Color subtitleColor, {
    bool isCurrentDevice = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: isCurrentDevice
            ? Border.all(color: Colors.green, width: 1.5)
            : Border.all(color: Colors.transparent),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: statusColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      deviceName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                    if (isCurrentDevice) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Current',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  deviceType,
                  style: TextStyle(
                    fontSize: 14,
                    color: subtitleColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  lastActive,
                  style: TextStyle(
                    fontSize: 12,
                    color: subtitleColor,
                  ),
                ),
              ],
            ),
          ),
          if (!isCurrentDevice)
            IconButton(
              onPressed: () => _showRemoveDeviceDialog(context, deviceName),
              icon: Icon(
                Icons.remove_circle_outline,
                color: Colors.red,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }

  void _showRemoveDeviceDialog(BuildContext context, String deviceName) {
    Get.dialog(
      AlertDialog(
        title: const Text('Remove Device'),
        content: Text(
            'Are you sure you want to remove "$deviceName" from your account?'),
        actions: [
          TextButton(
            onPressed: () => NavigationUtils.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              NavigationUtils.pop(context);
              NavigationUtils.showSuccessSnackBar(
                context,
                message: 'Device removed successfully',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}
