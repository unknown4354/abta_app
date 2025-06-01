import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../services/logout_service.dart';

/// LogoutButton - A customizable logout button widget
class LogoutButton extends StatelessWidget {
  final String? text;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool showIcon;
  final bool showConfirmation;
  final VoidCallback? onLogoutSuccess;
  final VoidCallback? onLogoutError;

  const LogoutButton({
    Key? key,
    this.text,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.borderRadius,
    this.padding,
    this.showIcon = true,
    this.showConfirmation = true,
    this.onLogoutSuccess,
    this.onLogoutError,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GetBuilder<AuthController>(
      builder: (authController) {
        return Obx(() {
          final logoutService = Get.find<LogoutService>();
          final isLoggingOut = logoutService.isLoggingOut.value;

          return ElevatedButton(
            onPressed: isLoggingOut ? null : () => _handleLogout(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: backgroundColor ?? Colors.red,
              foregroundColor: textColor ?? Colors.white,
              padding:
                  padding ?? EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius ?? 8),
              ),
            ),
            child: isLoggingOut
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            textColor ?? Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Text('Logging out...'),
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showIcon) ...[
                        Icon(icon ?? Icons.logout, size: 18),
                        SizedBox(width: 8),
                      ],
                      Text(text ?? 'Logout'),
                    ],
                  ),
          );
        });
      },
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    try {
      final authController = Get.find<AuthController>();

      if (showConfirmation) {
        await authController.logout();
      } else {
        await authController.logout(forceLogout: true);
      }

      onLogoutSuccess?.call();
    } catch (e) {
      onLogoutError?.call();
    }
  }
}

/// LogoutListTile - A list tile with logout functionality
class LogoutListTile extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final IconData? leadingIcon;
  final Color? iconColor;
  final Color? textColor;
  final bool showConfirmation;
  final VoidCallback? onLogoutSuccess;
  final VoidCallback? onLogoutError;

  const LogoutListTile({
    Key? key,
    this.title,
    this.subtitle,
    this.leadingIcon,
    this.iconColor,
    this.textColor,
    this.showConfirmation = true,
    this.onLogoutSuccess,
    this.onLogoutError,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
      builder: (authController) {
        return Obx(() {
          final logoutService = Get.find<LogoutService>();
          final isLoggingOut = logoutService.isLoggingOut.value;

          return ListTile(
            leading: isLoggingOut
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        iconColor ?? Colors.red,
                      ),
                    ),
                  )
                : Icon(
                    leadingIcon ?? Icons.logout,
                    color: iconColor ?? Colors.red,
                  ),
            title: Text(
              title ?? 'Logout',
              style: TextStyle(
                color: textColor ?? Colors.red,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: subtitle != null
                ? Text(
                    subtitle!,
                    style: TextStyle(
                      color: (textColor ?? Colors.red).withOpacity(0.7),
                    ),
                  )
                : null,
            trailing: isLoggingOut ? null : Icon(Icons.chevron_right),
            onTap: isLoggingOut ? null : () => _handleLogout(context),
          );
        });
      },
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    try {
      final authController = Get.find<AuthController>();

      if (showConfirmation) {
        await authController.logout();
      } else {
        await authController.logout(forceLogout: true);
      }

      onLogoutSuccess?.call();
    } catch (e) {
      onLogoutError?.call();
    }
  }
}

/// SessionTimeoutDialog - Shows when session is about to expire
class SessionTimeoutDialog extends StatelessWidget {
  final Duration timeRemaining;
  final VoidCallback? onExtendSession;
  final VoidCallback? onLogoutNow;

  const SessionTimeoutDialog({
    Key? key,
    required this.timeRemaining,
    this.onExtendSession,
    this.onLogoutNow,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.access_time, color: Colors.orange, size: 24),
          SizedBox(width: 8),
          Text('Session Expiring', style: TextStyle(fontSize: 18)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Your session will expire in ${timeRemaining.inMinutes} minutes due to inactivity.',
          ),
          SizedBox(height: 12),
          Text(
            'Would you like to extend your session or logout now?',
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: onLogoutNow,
          child: Text('Logout Now', style: TextStyle(color: Colors.red)),
        ),
        ElevatedButton(
          onPressed: onExtendSession,
          child: Text('Extend Session'),
        ),
      ],
    );
  }

  /// Static method to show the session timeout dialog
  static Future<bool?> show(
    BuildContext context, {
    required Duration timeRemaining,
    VoidCallback? onExtendSession,
    VoidCallback? onLogoutNow,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => SessionTimeoutDialog(
        timeRemaining: timeRemaining,
        onExtendSession: () {
          Navigator.of(context).pop(true);
          onExtendSession?.call();
        },
        onLogoutNow: () {
          Navigator.of(context).pop(false);
          onLogoutNow?.call();
        },
      ),
    );
  }
}

/// LogoutProgressDialog - Shows progress during logout
class LogoutProgressDialog extends StatelessWidget {
  final String? message;
  final double? progress;

  const LogoutProgressDialog({
    Key? key,
    this.message,
    this.progress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 3,
          ),
          SizedBox(height: 16),
          Text(
            message ?? 'Logging out...',
            style: TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          if (progress != null) ...[
            SizedBox(height: 8),
            Text(
              '${(progress! * 100).toInt()}%',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Static method to show the logout progress dialog
  static void show(BuildContext context, {String? message, double? progress}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => LogoutProgressDialog(
        message: message,
        progress: progress,
      ),
    );
  }
}

/// EmergencyLogoutButton - For critical security situations
class EmergencyLogoutButton extends StatelessWidget {
  final String? text;
  final String reason;
  final VoidCallback? onPressed;

  const EmergencyLogoutButton({
    Key? key,
    this.text,
    required this.reason,
    this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => _handleEmergencyLogout(context),
      icon: Icon(Icons.security, color: Colors.white),
      label: Text(text ?? 'Emergency Logout'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red[700],
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }

  Future<void> _handleEmergencyLogout(BuildContext context) async {
    try {
      final logoutService = Get.find<LogoutService>();
      await logoutService.emergencyLogout(reason: reason);
      onPressed?.call();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Emergency logout failed: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
