import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NavigationUtils {
  static void pop<T>(BuildContext context, [T? result]) {
    try {
      // First try to close any open snackbars safely
      if (Get.isSnackbarOpen) {
        try {
          Get.back();
        } catch (e) {
          debugPrint('Error closing snackbar: $e');
        }
      }

      // Then try to close any open dialogs
      if (Get.isDialogOpen ?? false) {
        try {
          Get.back(result: result);
        } catch (e) {
          debugPrint('Error closing dialog: $e');
        }
      }

      // Finally, try to pop the current route
      try {
        Navigator.of(context).pop(result);
      } catch (e) {
        debugPrint('Error during navigation: $e');
      }
    } catch (e) {
      debugPrint('Error during navigation: $e');
      // Last resort fallback
      Navigator.of(context).pop(result);
    }
  }

  static void toNamed(String routeName, {Map<String, dynamic>? arguments}) {
    try {
      // Skip trying to close snackbars, which seems to be causing the error
      // Instead, just navigate directly
      Get.toNamed(routeName, arguments: arguments);
    } catch (e) {
      debugPrint('Error navigating to $routeName: $e');
      // Fallback to Navigator if GetX fails
      if (Get.context != null) {
        try {
          Navigator.of(Get.context!).pushNamed(
            routeName,
            arguments: arguments,
          );
        } catch (navigatorError) {
          debugPrint('Failed to navigate using Navigator: $navigatorError');
        }
      } else {
        debugPrint('No context available for navigation fallback');
      }
    }
  }

  static void showSnackBar(
    BuildContext context, {
    required String message,
    String? title,
    Color? backgroundColor,
    Color? textColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    try {
      // First try to close any existing snackbar
      if (Get.isSnackbarOpen) {
        try {
          Get.back();
        } catch (e) {
          debugPrint('Error closing existing snackbar: $e');
        }
      }

      // Then show the new snackbar
      Get.snackbar(
        title ?? '',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: backgroundColor ?? Theme.of(context).cardColor,
        colorText: textColor ?? Theme.of(context).textTheme.bodyLarge?.color,
        duration: duration,
        margin: const EdgeInsets.all(16),
        borderRadius: 8,
        isDismissible: true,
        forwardAnimationCurve: Curves.easeOutBack,
      );
    } catch (e) {
      debugPrint('Error showing GetX snackbar: $e');
      // Fallback to ScaffoldMessenger if GetX fails
      try {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: backgroundColor,
            behavior: SnackBarBehavior.floating,
            duration: duration,
          ),
        );
      } catch (e) {
        debugPrint('Failed to show fallback snackbar: $e');
      }
    }
  }

  static void showErrorSnackBar(BuildContext context,
      {required String message}) {
    try {
      // First try to close any existing snackbar
      if (Get.isSnackbarOpen) {
        try {
          Get.back();
        } catch (e) {
          debugPrint('Error closing existing snackbar: $e');
        }
      }

      // Then show the error snackbar
      Get.snackbar(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        duration: const Duration(seconds: 3),
        isDismissible: true,
        dismissDirection: DismissDirection.horizontal,
      );
    } catch (e) {
      debugPrint('Error showing error snackbar: $e');
      // Fallback to ScaffoldMessenger if GetX fails
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  static void showSuccessSnackBar(BuildContext context,
      {required String message}) {
    try {
      // First try to close any existing snackbar
      if (Get.isSnackbarOpen) {
        try {
          Get.back();
        } catch (e) {
          debugPrint('Error closing existing snackbar: $e');
        }
      }

      // Then show the success snackbar
      Get.snackbar(
        'Success',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
        duration: const Duration(seconds: 3),
        isDismissible: true,
        dismissDirection: DismissDirection.horizontal,
      );
    } catch (e) {
      debugPrint('Error showing success snackbar: $e');
      // Fallback to ScaffoldMessenger if GetX fails
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  static Future<T?> showDialog<T>({
    required BuildContext context,
    required Widget Function(BuildContext) builder,
    bool barrierDismissible = true,
  }) async {
    try {
      // Skip trying to close snackbars, which seems to be causing the error
      // Instead, just show the dialog directly
      return await Get.dialog<T>(
        builder(context),
        barrierDismissible: barrierDismissible,
      );
    } catch (e) {
      debugPrint('Error showing dialog: $e');
      // Fallback to standard dialog if GetX fails
      return await showDialog<T>(
        context: context,
        builder: builder,
        barrierDismissible: barrierDismissible,
      );
    }
  }
}
