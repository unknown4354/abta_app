import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';

/// Enhanced Navigation Service
///
/// This service provides a robust and consistent interface for navigation
/// throughout the app with comprehensive error handling, logging, and
/// state management.
class NavigationService extends GetxService {
  static NavigationService get to => Get.find<NavigationService>();

  // Navigation state tracking
  final RxList<String> _navigationHistory = <String>[].obs;
  final RxString _currentRoute = ''.obs;
  final RxBool _isNavigating = false.obs;

  // Getters
  List<String> get navigationHistory => _navigationHistory.toList();
  String get currentRoute => _currentRoute.value;
  bool get isNavigating => _isNavigating.value;
  bool get canGoBack => _navigationHistory.length > 1;

  @override
  void onInit() {
    super.onInit();
    _setupRouteObserver();
  }

  /// Setup route observer to track navigation
  void _setupRouteObserver() {
    ever(_currentRoute, (String route) {
      if (route.isNotEmpty &&
          (_navigationHistory.isEmpty || _navigationHistory.last != route)) {
        _navigationHistory.add(route);
        _logNavigation('Route changed to: $route');
      }
    });
  }

  /// Enhanced navigation with error handling and validation
  Future<T?> navigateTo<T>(
    String routeName, {
    Map<String, dynamic>? arguments,
    bool clearStack = false,
    bool preventDuplicates = true,
  }) async {
    try {
      // Validate route
      if (!_isValidRoute(routeName)) {
        _logError('Invalid route: $routeName');
        return _handleInvalidRoute<T>();
      }

      // Prevent duplicate navigation
      if (preventDuplicates && _currentRoute.value == routeName) {
        _logNavigation('Preventing duplicate navigation to: $routeName');
        return null;
      }

      // Set navigation state
      _isNavigating.value = true;
      _logNavigation('Navigating to: $routeName');

      dynamic result;

      if (clearStack) {
        result = await Get.offAllNamed(routeName, arguments: arguments);
        _navigationHistory.clear();
      } else {
        result = await Get.toNamed(routeName, arguments: arguments);
      }

      _currentRoute.value = routeName;
      return result as T?;
    } catch (e) {
      _logError('Navigation error to $routeName: $e');
      return _handleNavigationError<T>(routeName, e);
    } finally {
      _isNavigating.value = false;
    }
  }

  /// Navigate and replace current route
  Future<T?> navigateToAndReplace<T>(
    String routeName, {
    Map<String, dynamic>? arguments,
  }) async {
    try {
      if (!_isValidRoute(routeName)) {
        _logError('Invalid route for replace: $routeName');
        return _handleInvalidRoute<T>();
      }

      _isNavigating.value = true;
      _logNavigation('Replacing current route with: $routeName');

      final result = await Get.offNamed(routeName, arguments: arguments);

      // Update navigation history
      if (_navigationHistory.isNotEmpty) {
        _navigationHistory.removeLast();
      }
      _currentRoute.value = routeName;

      return result as T?;
    } catch (e) {
      _logError('Replace navigation error to $routeName: $e');
      return _handleNavigationError<T>(routeName, e);
    } finally {
      _isNavigating.value = false;
    }
  }

  /// Navigate and clear all previous routes
  Future<T?> navigateToAndClearStack<T>(
    String routeName, {
    Map<String, dynamic>? arguments,
  }) async {
    return navigateTo<T>(
      routeName,
      arguments: arguments,
      clearStack: true,
    );
  }

  /// Enhanced back navigation with validation
  void goBack<T>({T? result, String? fallbackRoute}) {
    try {
      if (!canGoBack) {
        _logNavigation('Cannot go back - navigation history is empty');

        if (fallbackRoute != null && _isValidRoute(fallbackRoute)) {
          _logNavigation('Using fallback route: $fallbackRoute');
          navigateTo(fallbackRoute);
        } else {
          _logNavigation('No fallback route - staying on current page');
        }
        return;
      }

      _logNavigation('Going back from: ${_currentRoute.value}');

      // Update navigation history
      if (_navigationHistory.isNotEmpty) {
        _navigationHistory.removeLast();
        if (_navigationHistory.isNotEmpty) {
          _currentRoute.value = _navigationHistory.last;
        }
      }

      Get.back(result: result);
    } catch (e) {
      _logError('Error going back: $e');

      // Fallback handling
      if (fallbackRoute != null && _isValidRoute(fallbackRoute)) {
        navigateTo(fallbackRoute);
      }
    }
  }

  /// Navigate to a specific page widget
  Future<T?> navigateToPage<T>(
    Widget page, {
    String? routeName,
    bool fullscreenDialog = false,
    Duration? transitionDuration,
  }) async {
    try {
      _isNavigating.value = true;
      _logNavigation('Navigating to page widget: ${page.runtimeType}');

      final result = await Get.to<T>(
        () => page,
        fullscreenDialog: fullscreenDialog,
        transition: Transition.cupertino,
        duration: transitionDuration ?? const Duration(milliseconds: 300),
      );

      if (routeName != null) {
        _currentRoute.value = routeName;
      }

      return result;
    } catch (e) {
      _logError('Error navigating to page widget: $e');
      return null;
    } finally {
      _isNavigating.value = false;
    }
  }

  /// Show modal bottom sheet with navigation handling
  Future<T?> showModalBottomSheet<T>({
    required Widget Function(BuildContext) builder,
    bool isScrollControlled = false,
    bool isDismissible = true,
    bool enableDrag = true,
    Color? backgroundColor,
    double? elevation,
    ShapeBorder? shape,
  }) async {
    try {
      _logNavigation('Showing modal bottom sheet');

      return await Get.bottomSheet<T>(
        builder(Get.context!),
        isScrollControlled: isScrollControlled,
        isDismissible: isDismissible,
        enableDrag: enableDrag,
        backgroundColor: backgroundColor,
        elevation: elevation,
        shape: shape,
      );
    } catch (e) {
      _logError('Error showing modal bottom sheet: $e');
      return null;
    }
  }

  /// Show dialog with navigation handling
  Future<T?> showDialogWithNavigation<T>({
    required Widget dialog,
    bool barrierDismissible = true,
    Color? barrierColor,
  }) async {
    try {
      _logNavigation('Showing dialog');

      return await Get.dialog<T>(
        dialog,
        barrierDismissible: barrierDismissible,
        barrierColor: barrierColor,
      );
    } catch (e) {
      _logError('Error showing dialog: $e');
      return null;
    }
  }

  /// Show custom dialog with navigation handling (alias for backward compatibility)
  Future<T?> showCustomDialog<T>({
    required Widget dialog,
    bool barrierDismissible = true,
    Color? barrierColor,
  }) async {
    return showDialogWithNavigation<T>(
      dialog: dialog,
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor,
    );
  }

  /// Enhanced snackbar with better styling and options
  void showSnackBar({
    required String message,
    String? title,
    SnackBarType type = SnackBarType.info,
    Duration duration = const Duration(seconds: 3),
    SnackPosition position = SnackPosition.BOTTOM,
    Widget? icon,
    VoidCallback? onTap,
    bool isDismissible = true,
  }) {
    try {
      // Close any existing snackbar
      if (Get.isSnackbarOpen) {
        Get.back();
      }

      final colorScheme = _getSnackBarColors(type);

      Get.snackbar(
        title ?? _getSnackBarTitle(type),
        message,
        snackPosition: position,
        backgroundColor: colorScheme['background'],
        colorText: colorScheme['text'],
        duration: duration,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        isDismissible: isDismissible,
        dismissDirection: DismissDirection.horizontal,
        forwardAnimationCurve: Curves.easeOutBack,
        reverseAnimationCurve: Curves.easeInBack,
        icon: icon ?? _getSnackBarIcon(type),
        onTap: onTap != null ? (_) => onTap() : null,
        mainButton: isDismissible
            ? TextButton(
                onPressed: () => Get.back(),
                child: const Text('Dismiss'),
              )
            : null,
      );

      _logNavigation('Showed ${type.name} snackbar: $message');
    } catch (e) {
      _logError('Error showing snackbar: $e');
      debugPrint('Fallback message: $message');
    }
  }

  /// Quick access methods for specific navigation destinations

  Future<dynamic> toHome() => navigateTo(AppRoutes.HOME);
  Future<dynamic> toLogin() => navigateTo(AppRoutes.LOGIN);
  Future<dynamic> toProfile() => navigateTo(AppRoutes.PROFILE);
  Future<dynamic> toSettings() => navigateTo(AppRoutes.SETTINGS);
  Future<dynamic> toBrokers() => navigateTo(AppRoutes.BROKERS);
  Future<dynamic> toTransporters() => navigateTo(AppRoutes.TRANSPORTERS);
  Future<dynamic> toDirectory() => navigateTo(AppRoutes.DIRECTORY);
  Future<dynamic> toHelp() => navigateTo(AppRoutes.HELP);
  Future<dynamic> toLanguage() => navigateTo(AppRoutes.LANGUAGE);
  Future<dynamic> toDriversSearch() => navigateTo(AppRoutes.DRIVERS_SEARCH);
  Future<dynamic> toDriverResults() => navigateTo(AppRoutes.DRIVER_RESULTS);
  Future<dynamic> toFleetOwnersSearch() =>
      navigateTo(AppRoutes.FLEET_OWNERS_SEARCH);

  /// Navigate to unified search with user type
  Future<dynamic> toUnifiedSearch({Map<String, dynamic>? arguments}) =>
      navigateTo(AppRoutes.UNIFIED_SEARCH, arguments: arguments);

  /// Authentication-related navigation
  Future<dynamic> toOTP() => navigateTo(AppRoutes.VERIFY_OTP);
  Future<dynamic> toRobustOTP() => navigateTo(AppRoutes.ROBUST_OTP);
  Future<dynamic> toRegister() => navigateTo(AppRoutes.REGISTER);

  /// Detail page navigation with arguments
  Future<dynamic> toBrokerDetails(Map<String, dynamic> brokerData) =>
      navigateTo(AppRoutes.BROKER_DETAILS, arguments: brokerData);

  Future<dynamic> toTransporterDetails(Map<String, dynamic> transporterData) =>
      navigateTo(AppRoutes.TRANSPORTER_DETAILS, arguments: transporterData);

  Future<dynamic> toDriverDetails(Map<String, dynamic> driverData) =>
      navigateTo(AppRoutes.DRIVER_DETAILS, arguments: driverData);

  Future<dynamic> toFleetOwnerDetails(Map<String, dynamic> fleetOwnerData) =>
      navigateTo(AppRoutes.FLEET_OWNER_DETAILS, arguments: fleetOwnerData);

  /// Logout and clear navigation stack
  Future<void> logout() async {
    try {
      _logNavigation('Logging out - clearing navigation stack');
      _navigationHistory.clear();
      await navigateToAndClearStack(AppRoutes.LOGIN);
    } catch (e) {
      _logError('Error during logout navigation: $e');
    }
  }

  /// Clear navigation history
  void clearNavigationHistory() {
    _navigationHistory.clear();
    _logNavigation('Navigation history cleared');
  }

  /// Private helper methods

  bool _isValidRoute(String route) {
    final allRoutes = [
      ...AppRoutes.authRoutes,
      ...AppRoutes.protectedRoutes,
      ...AppRoutes.publicRoutes,
    ];
    return allRoutes.contains(route);
  }

  T? _handleInvalidRoute<T>() {
    showSnackBar(
      message: 'Page not found',
      type: SnackBarType.error,
    );
    navigateTo(AppRoutes.NOT_FOUND);
    return null;
  }

  T? _handleNavigationError<T>(String routeName, dynamic error) {
    showSnackBar(
      message: 'Navigation failed',
      type: SnackBarType.error,
    );
    _logError('Failed to navigate to $routeName: $error');
    return null;
  }

  Map<String, Color> _getSnackBarColors(SnackBarType type) {
    switch (type) {
      case SnackBarType.success:
        return {
          'background': Colors.green.shade100,
          'text': Colors.green.shade900,
        };
      case SnackBarType.error:
        return {
          'background': Colors.red.shade100,
          'text': Colors.red.shade900,
        };
      case SnackBarType.warning:
        return {
          'background': Colors.orange.shade100,
          'text': Colors.orange.shade900,
        };
      case SnackBarType.info:
      default:
        return {
          'background': Get.theme.cardColor,
          'text': Get.textTheme.bodyLarge?.color ?? Colors.black,
        };
    }
  }

  String _getSnackBarTitle(SnackBarType type) {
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

  Widget _getSnackBarIcon(SnackBarType type) {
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

  void _logNavigation(String message) {
    debugPrint('🧭 NavigationService: $message');
  }

  void _logError(String message) {
    debugPrint('❌ NavigationService Error: $message');
  }
}

/// Snackbar types for consistent styling
enum SnackBarType {
  success,
  error,
  warning,
  info,
}
