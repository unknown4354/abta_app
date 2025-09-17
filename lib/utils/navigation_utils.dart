import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/navigation_service.dart';
import '../utils/firebase_error_handler.dart';
import '../widgets/enhanced_error_display.dart';

class NavigationUtils {
  /// Safe pop method with context fallback
  static void pop<T>(BuildContext context, [T? result]) {
    try {
      // Try using NavigationService first if available
      if (Get.isRegistered<NavigationService>()) {
        NavigationService.to.goBack(result: result);
        return;
      }

      // Fallback to direct GetX navigation
      if (Get.isSnackbarOpen || (Get.isDialogOpen ?? false)) {
        try {
          Get.back(result: result);
          return;
        } catch (e) {
          debugPrint('Error with GetX back navigation: $e');
        }
      }

      // Final fallback to Navigator
      Navigator.of(context).pop(result);
    } catch (e) {
      debugPrint('Error during navigation pop: $e');
      // Last resort - try Navigator directly
      try {
        Navigator.of(context).pop(result);
      } catch (navError) {
        debugPrint('Failed all navigation pop attempts: $navError');
      }
    }
  }

  /// Safe navigation to named route
  static Future<T?> toNamed<T>(
    String routeName, {
    Map<String, dynamic>? arguments,
  }) async {
    try {
      // Try using NavigationService first if available
      if (Get.isRegistered<NavigationService>()) {
        return await NavigationService.to.navigateTo<T>(
          routeName,
          arguments: arguments,
        );
      }

      // Fallback to direct GetX navigation
      return await Get.toNamed<T>(routeName, arguments: arguments);
    } catch (e) {
      debugPrint('Error navigating to $routeName: $e');

      // Final fallback to Navigator if context is available
      if (Get.context != null) {
        try {
          return await Navigator.of(Get.context!).pushNamed(
            routeName,
            arguments: arguments,
          ) as T?;
        } catch (navigatorError) {
          debugPrint('Failed to navigate using Navigator: $navigatorError');
        }
      }
      return null;
    }
  }

  /// Safe navigation to page widget
  static Future<T?> toPage<T>(
    Widget page, {
    String? routeName,
    bool fullscreenDialog = false,
  }) async {
    try {
      // Try using NavigationService first if available
      if (Get.isRegistered<NavigationService>()) {
        return await NavigationService.to.navigateToPage<T>(
          page,
          routeName: routeName,
          fullscreenDialog: fullscreenDialog,
        );
      }

      // Fallback to direct GetX navigation
      return await Get.to<T>(
        () => page,
        fullscreenDialog: fullscreenDialog,
      );
    } catch (e) {
      debugPrint('Error navigating to page: $e');
      return null;
    }
  }

  /// Enhanced snackbar with fallback mechanisms
  static void showSnackBar(
    BuildContext context, {
    required String message,
    String? title,
    SnackBarType type = SnackBarType.info,
    Color? backgroundColor,
    Color? textColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    try {
      // Try using NavigationService first if available
      if (Get.isRegistered<NavigationService>()) {
        NavigationService.to.showSnackBar(
          message: message,
          title: title,
          type: type,
          duration: duration,
        );
        return;
      }

      // Fallback to direct GetX snackbar
      _showGetXSnackBar(
        message: message,
        title: title,
        type: type,
        backgroundColor: backgroundColor,
        textColor: textColor,
        duration: duration,
      );
    } catch (e) {
      debugPrint('Error showing snackbar: $e');
      // Final fallback to ScaffoldMessenger
      _showScaffoldSnackBar(
        context,
        message: message,
        backgroundColor: backgroundColor ?? _getTypeColor(type),
        duration: duration,
      );
    }
  }

  /// Show error snackbar
  static void showErrorSnackBar(
    BuildContext context, {
    required String message,
    String title = 'Error',
  }) {
    showSnackBar(
      context,
      message: message,
      title: title,
      type: SnackBarType.error,
    );
  }

  /// Show enhanced error snackbar with Firebase Auth error handling
  static void showEnhancedErrorSnackBar(
    BuildContext context, {
    required String message,
    ErrorSeverity severity = ErrorSeverity.error,
    String? suggestedAction,
    VoidCallback? onRetry,
    Duration duration = const Duration(seconds: 4),
  }) {
    try {
      EnhancedErrorSnackBar.show(
        context,
        message: message,
        severity: severity,
        suggestedAction: suggestedAction,
        onRetry: onRetry,
        duration: duration,
      );
    } catch (e) {
      debugPrint('Error showing enhanced error snackbar: $e');
      // Fallback to regular error snackbar
      showErrorSnackBar(context, message: message);
    }
  }

  /// Show Firebase Auth error with enhanced handling
  static void showFirebaseErrorSnackBar(
    BuildContext context,
    FirebaseAuthException exception, {
    VoidCallback? onRetry,
    Duration duration = const Duration(seconds: 4),
  }) {
    try {
      EnhancedErrorSnackBar.showFirebaseError(
        context,
        exception,
        onRetry: onRetry,
        duration: duration,
      );
    } catch (e) {
      debugPrint('Error showing Firebase error snackbar: $e');
      // Fallback to regular error snackbar with Firebase error message
      final errorMessage = FirebaseErrorHandler.getErrorMessage(exception);
      showErrorSnackBar(context, message: errorMessage);
    }
  }

  /// Show success snackbar
  static void showSuccessSnackBar(
    BuildContext context, {
    required String message,
    String title = 'Success',
  }) {
    showSnackBar(
      context,
      message: message,
      title: title,
      type: SnackBarType.success,
    );
  }

  /// Show warning snackbar
  static void showWarningSnackBar(
    BuildContext context, {
    required String message,
    String title = 'Warning',
  }) {
    showSnackBar(
      context,
      message: message,
      title: title,
      type: SnackBarType.warning,
    );
  }

  /// Show info snackbar
  static void showInfoSnackBar(
    BuildContext context, {
    required String message,
    String title = 'Info',
  }) {
    showSnackBar(
      context,
      message: message,
      title: title,
      type: SnackBarType.info,
    );
  }

  /// Enhanced dialog with fallback mechanisms
  static Future<T?> showDialog<T>({
    required BuildContext context,
    required Widget Function(BuildContext) builder,
    bool barrierDismissible = true,
  }) async {
    try {
      // Try using NavigationService first if available
      if (Get.isRegistered<NavigationService>()) {
        return await NavigationService.to.showDialogWithNavigation<T>(
          dialog: builder(context),
          barrierDismissible: barrierDismissible,
        );
      }

      // Fallback to direct GetX dialog
      return await Get.dialog<T>(
        builder(context),
        barrierDismissible: barrierDismissible,
      );
    } catch (e) {
      debugPrint('Error showing dialog with GetX: $e');

      // Final fallback to standard Flutter dialog
      return await showDialog<T>(
        context: context,
        builder: builder,
        barrierDismissible: barrierDismissible,
      );
    }
  }

  /// Show bottom sheet with enhanced error handling
  static Future<T?> showBottomSheet<T>({
    required BuildContext context,
    required Widget Function(BuildContext) builder,
    bool isScrollControlled = false,
    bool isDismissible = true,
  }) async {
    try {
      // Try using NavigationService first if available
      if (Get.isRegistered<NavigationService>()) {
        return await NavigationService.to.showModalBottomSheet<T>(
          builder: builder,
          isScrollControlled: isScrollControlled,
          isDismissible: isDismissible,
        );
      }

      // Fallback to direct GetX bottom sheet
      return await Get.bottomSheet<T>(
        builder(context),
        isScrollControlled: isScrollControlled,
        isDismissible: isDismissible,
      );
    } catch (e) {
      debugPrint('Error showing bottom sheet: $e');

      // Final fallback to standard Flutter bottom sheet
      return await showModalBottomSheet<T>(
        context: context,
        builder: builder,
        isScrollControlled: isScrollControlled,
        isDismissible: isDismissible,
      );
    }
  }

  /// Private helper methods

  static void _showGetXSnackBar({
    required String message,
    String? title,
    SnackBarType type = SnackBarType.info,
    Color? backgroundColor,
    Color? textColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    try {
      // Close any existing snackbar safely
      if (Get.isSnackbarOpen) {
        try {
          Get.back();
        } catch (e) {
          debugPrint('Error closing existing snackbar: $e');
        }
      }

      Get.snackbar(
        title ?? _getTypeTitle(type),
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: backgroundColor ?? _getTypeColor(type),
        colorText: textColor ?? _getTypeTextColor(type),
        duration: duration,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        isDismissible: true,
        dismissDirection: DismissDirection.horizontal,
        forwardAnimationCurve: Curves.easeOutBack,
        reverseAnimationCurve: Curves.easeInBack,
        icon: _getTypeIcon(type),
      );
    } catch (e) {
      debugPrint('Error showing GetX snackbar: $e');
      rethrow;
    }
  }

  static void _showScaffoldSnackBar(
    BuildContext context, {
    required String message,
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          duration: duration,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } catch (e) {
      debugPrint('Failed to show scaffold snackbar: $e');
    }
  }

  static String _getTypeTitle(SnackBarType type) {
    switch (type) {
      case SnackBarType.success:
        return 'Success';
      case SnackBarType.error:
        return 'Error';
      case SnackBarType.warning:
        return 'Warning';
      case SnackBarType.info:
      default:
        return 'Info';
    }
  }

  static Color _getTypeColor(SnackBarType type) {
    switch (type) {
      case SnackBarType.success:
        return Colors.green.shade100;
      case SnackBarType.error:
        return Colors.red.shade100;
      case SnackBarType.warning:
        return Colors.orange.shade100;
      case SnackBarType.info:
      default:
        return Colors.blue.shade100;
    }
  }

  static Color _getTypeTextColor(SnackBarType type) {
    switch (type) {
      case SnackBarType.success:
        return Colors.green.shade900;
      case SnackBarType.error:
        return Colors.red.shade900;
      case SnackBarType.warning:
        return Colors.orange.shade900;
      case SnackBarType.info:
      default:
        return Colors.blue.shade900;
    }
  }

  static Widget _getTypeIcon(SnackBarType type) {
    switch (type) {
      case SnackBarType.success:
        return Icon(Icons.check_circle, color: Colors.green.shade700);
      case SnackBarType.error:
        return Icon(Icons.error, color: Colors.red.shade700);
      case SnackBarType.warning:
        return Icon(Icons.warning, color: Colors.orange.shade700);
      case SnackBarType.info:
      default:
        return Icon(Icons.info, color: Colors.blue.shade700);
    }
  }
}
