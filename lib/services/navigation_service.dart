import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../models/route_entry.dart';

/// Custom Navigation Observer for tracking route changes
class AppNavigationObserver extends NavigatorObserver {
  final NavigationService navigationService;

  AppNavigationObserver(this.navigationService);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);

    if (route.settings.name != null) {
      navigationService._onRouteChanged(route.settings.name!);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);

    if (previousRoute?.settings.name != null) {
      navigationService._onRoutePop(previousRoute!.settings.name!);
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);

    if (newRoute?.settings.name != null) {
      navigationService._onRouteReplaced(newRoute!.settings.name!);
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);

    if (route.settings.name != null) {
      navigationService._onRouteRemoved(route.settings.name!);
    }
  }
}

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
  final RxMap<String, dynamic> _currentArguments = <String, dynamic>{}.obs;
  final RxBool _isNavigating = false.obs;

  // Enhanced tracking for duplicate prevention
  final RxString _lastNavigationRequest = ''.obs;
  final RxInt _lastNavigationTimestamp = 0.obs;
  final int _duplicatePreventionDelayMs = 300; // Prevent rapid duplicate taps

  // Route observer to track GetX navigation
  late final NavigatorObserver _routeObserver;

  // Timer for periodic route checking
  Timer? _routeCheckTimer;

  // Getters
  List<String> get navigationHistory => _navigationHistory.toList();
  String get currentRoute => _currentRoute.value;
  bool get isNavigating => _isNavigating.value;
  bool get canGoBack => _navigationHistory.length > 1;

  @override
  void onInit() {
    super.onInit();
    _initializeRouteObserver();
    _setupRouteTracking();
    _initializeCurrentRoute();
  }

  /// Initialize route observer for proper navigation tracking
  void _initializeRouteObserver() {
    _routeObserver = AppNavigationObserver(this);
  }

  /// Get route observer instance for app-wide usage
  NavigatorObserver get routeObserver => _routeObserver;

  /// Initialize current route tracking
  void _initializeCurrentRoute() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final currentRouteName = Get.currentRoute;
        if (currentRouteName.isNotEmpty) {
          _updateCurrentRoute(currentRouteName);
          _logNavigation('Initialized current route: $currentRouteName');
        }
      } catch (e) {
        _logError('Failed to initialize current route: $e');
      }
    });
  }

  /// Setup route tracking with proper GetX integration
  void _setupRouteTracking() {
    // Setup reactive route observer
    ever(_currentRoute, (String route) {
      if (route.isNotEmpty) {
        _addToNavigationHistory(route);
      }
    });

    // Set up periodic route checking to catch GetX navigation changes
    _setupPeriodicRouteCheck();
  }

  /// Setup periodic route checking to sync with GetX navigation
  void _setupPeriodicRouteCheck() {
    // Check route changes every 500ms to stay synced with GetX (reduced frequency)
    _routeCheckTimer =
        Timer.periodic(const Duration(milliseconds: 500), (timer) {
      try {
        final currentRoute = Get.currentRoute;
        if (currentRoute.isNotEmpty && currentRoute != _currentRoute.value) {
          _updateCurrentRoute(currentRoute);
        }
      } catch (e) {
        // Silently handle errors to avoid spam
      }
    });
  }

  @override
  void onClose() {
    _routeCheckTimer?.cancel();
    super.onClose();
  }

  /// Update current route and sync navigation state
  void _updateCurrentRoute(String routeName) {
    if (routeName != _currentRoute.value) {
      _currentRoute.value = routeName;
      _logNavigation('Route changed to: $routeName');
    }
  }

  /// Add route to navigation history if not duplicate
  void _addToNavigationHistory(String route) {
    if (_navigationHistory.isEmpty || _navigationHistory.last != route) {
      _navigationHistory.add(route);
      _logNavigation(
          'Added to navigation history: $route (total: ${_navigationHistory.length})');
    }
  }

  /// Route observer callbacks for proper navigation tracking
  void _onRouteChanged(String routeName) {
    _logNavigation('Route observer: Route changed to $routeName');
    _updateCurrentRoute(routeName);
  }

  void _onRoutePop(String routeName) {
    _logNavigation('Route observer: Route popped to $routeName');
    if (_navigationHistory.isNotEmpty) {
      _navigationHistory.removeLast();
    }
    _updateCurrentRoute(routeName);
  }

  void _onRouteReplaced(String routeName) {
    _logNavigation('Route observer: Route replaced with $routeName');
    if (_navigationHistory.isNotEmpty) {
      _navigationHistory.removeLast();
    }
    _updateCurrentRoute(routeName);
  }

  void _onRouteRemoved(String routeName) {
    _logNavigation('Route observer: Route removed $routeName');
    if (_navigationHistory.isNotEmpty && _navigationHistory.last == routeName) {
      _navigationHistory.removeLast();
    }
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

      // Create navigation request identifier
      final navigationRequest =
          _createNavigationRequestId(routeName, arguments);

      // Prevent rapid duplicate navigation requests
      if (preventDuplicates && _isDuplicateRequest(navigationRequest)) {
        _logNavigation(
            'Preventing duplicate/rapid navigation request: $routeName');
        return null;
      }

      // Enhanced duplicate prevention logic
      if (preventDuplicates &&
          _shouldPreventDuplicateNavigation(routeName, arguments)) {
        // Silently prevent duplicate navigation
        return null;
      }

      // Record navigation request
      _lastNavigationRequest.value = navigationRequest;
      _lastNavigationTimestamp.value = DateTime.now().millisecondsSinceEpoch;

      // Set navigation state
      _isNavigating.value = true;
      _logNavigation('Navigating to: $routeName');

      // Add current route to history before navigating (if not clearing stack)
      if (!clearStack) {
        final currentRoute = Get.currentRoute;
        if (currentRoute.isNotEmpty &&
            (_navigationHistory.isEmpty ||
                _navigationHistory.last != currentRoute)) {
          _addToNavigationHistory(currentRoute);
        }
      }

      dynamic result;

      if (clearStack) {
        result = await Get.offAllNamed(routeName, arguments: arguments);
        _navigationHistory.clear();
        _addToNavigationHistory(routeName);
      } else {
        result = await Get.toNamed(routeName, arguments: arguments);
      }

      // Update current state after successful navigation
      _updateNavigationState(routeName, arguments);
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

      // Create navigation request identifier
      final navigationRequest =
          _createNavigationRequestId(routeName, arguments);

      // Prevent rapid duplicate navigation requests
      if (_isDuplicateRequest(navigationRequest)) {
        _logNavigation(
            'Preventing duplicate/rapid replace navigation: $routeName');
        return null;
      }

      _isNavigating.value = true;
      _logNavigation('Replacing current route with: $routeName');

      final result = await Get.offNamed(routeName, arguments: arguments);

      // Update navigation history for replacement
      if (_navigationHistory.isNotEmpty) {
        _navigationHistory.removeLast();
      }

      _updateNavigationState(routeName, arguments);
      _lastNavigationRequest.value = navigationRequest;
      _lastNavigationTimestamp.value = DateTime.now().millisecondsSinceEpoch;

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
      _logNavigation(
          'Attempting to go back. History length: ${_navigationHistory.length}');
      _logNavigation('Current route: ${_currentRoute.value}');

      // Safely log navigation history
      try {
        final historyString = _navigationHistory.join(' → ');
        _logNavigation('Navigation history: $historyString');
      } catch (e) {
        _logNavigation(
            'Navigation history: [${_navigationHistory.length} routes]');
        _logError('Error logging navigation history: $e');
      }

      // Check if we can actually go back using GetX
      if (Get.context == null || !Navigator.of(Get.context!).canPop()) {
        _logNavigation('Cannot go back - no routes to pop or no context');

        // Use fallback route or navigate to home
        final fallback = fallbackRoute ?? AppRoutes.HOME;
        if (_isValidRoute(fallback)) {
          _logNavigation('Using fallback route: $fallback');
          navigateTo(fallback);
        } else {
          _logNavigation('Invalid fallback route - staying on current page');
        }
        return;
      }

      _logNavigation('Going back from: ${_currentRoute.value}');

      // Clear arguments when going back as they may not be relevant
      _currentArguments.clear();

      // Perform the actual back navigation
      // The route observer will handle updating the navigation history
      Get.back(result: result);
    } catch (e) {
      _logError('Error going back: $e');

      // Enhanced fallback handling
      try {
        final fallback = fallbackRoute ?? AppRoutes.HOME;
        if (_isValidRoute(fallback)) {
          _logNavigation('Error fallback: navigating to $fallback');
          navigateTo(fallback);
        } else {
          _logNavigation('Error fallback: navigating to home');
          navigateTo(AppRoutes.HOME);
        }
      } catch (fallbackError) {
        _logError('Fallback navigation also failed: $fallbackError');
      }
    }
  }

  /// Navigate to a specific page widget
  Future<T?> navigateToPage<T>(
    Widget page, {
    String? routeName,
    bool fullscreenDialog = false,
    Duration? transitionDuration,
    bool preventDuplicates = true,
  }) async {
    try {
      final pageTypeName = page.runtimeType.toString();

      // Use a proper route name for page navigation
      final effectiveRouteName = routeName ?? '/page/$pageTypeName';

      // Prevent duplicate page navigation
      if (preventDuplicates &&
          _lastNavigationRequest.value.contains(pageTypeName)) {
        final timeSinceLastNavigation = DateTime.now().millisecondsSinceEpoch -
            _lastNavigationTimestamp.value;
        if (timeSinceLastNavigation < _duplicatePreventionDelayMs) {
          _logNavigation(
              'Preventing duplicate page navigation to: $pageTypeName');
          return null;
        }
      }

      _isNavigating.value = true;
      _logNavigation(
          'Navigating to page widget: $pageTypeName -> $effectiveRouteName');

      // Add current route to navigation history before navigating
      final currentRoute = Get.currentRoute;
      if (currentRoute.isNotEmpty &&
          (_navigationHistory.isEmpty ||
              _navigationHistory.last != currentRoute)) {
        _addToNavigationHistory(currentRoute);
      }

      final result = await Get.to<T>(
        () => page,
        fullscreenDialog: fullscreenDialog,
        transition: Transition.cupertino,
        duration: transitionDuration ?? const Duration(milliseconds: 300),
      );

      // Update navigation state with the effective route name
      _updateNavigationState(effectiveRouteName, {});

      // Record page navigation
      _lastNavigationRequest.value = 'page_$pageTypeName';
      _lastNavigationTimestamp.value = DateTime.now().millisecondsSinceEpoch;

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
      // Close any existing snackbar safely
      if (Get.isSnackbarOpen) {
        try {
          Get.back();
        } catch (e) {
          _logError('Error closing existing snackbar: $e');
        }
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
                onPressed: () {
                  try {
                    Get.back();
                  } catch (e) {
                    _logError('Error dismissing snackbar: $e');
                  }
                },
                child: Text('dismiss'.tr),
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
  Future<dynamic> toRegister() => navigateTo(AppRoutes.DYNAMIC_REGISTER);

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
      _currentArguments.clear();
      _lastNavigationRequest.value = '';
      _lastNavigationTimestamp.value = 0;
      await navigateToAndClearStack(AppRoutes.SPLASH);
    } catch (e) {
      _logError('Error during logout navigation: $e');
    }
  }

  /// Clear navigation history
  void clearNavigationHistory() {
    _navigationHistory.clear();
    _logNavigation('Navigation history cleared');
  }

  /// Reset navigation state completely
  void resetNavigationState() {
    _navigationHistory.clear();
    _currentRoute.value = '';
    _currentArguments.clear();
    _lastNavigationRequest.value = '';
    _lastNavigationTimestamp.value = 0;
    _isNavigating.value = false;
    _logNavigation('Navigation state reset');
  }

  /// Private helper methods

  /// Create a unique identifier for navigation requests
  String _createNavigationRequestId(
      String routeName, Map<String, dynamic>? arguments) {
    String argumentsHash = '';

    if (arguments != null && arguments.isNotEmpty) {
      try {
        // Safely convert arguments to string, handling complex objects
        final safeArguments = <String, dynamic>{};
        arguments.forEach((key, value) {
          if (value is RouteEntry) {
            safeArguments[key] =
                value.displayString; // Use display string instead of object
          } else if (value is List) {
            // Handle lists that might contain RouteEntry objects
            final list = value as List;
            final safeList = list.map((item) {
              if (item is RouteEntry) {
                return item.displayString;
              }
              return item?.toString() ?? 'null';
            }).toList();
            safeArguments[key] = safeList;
          } else {
            safeArguments[key] = value;
          }
        });
        argumentsHash = safeArguments.toString();
      } catch (e) {
        // Fallback to empty string if conversion fails
        argumentsHash = 'args_conversion_error';
        _logError('Error converting arguments to string: $e');
      }
    }

    return '$routeName|$argumentsHash';
  }

  /// Check if this is a duplicate navigation request (considering timing)
  bool _isDuplicateRequest(String navigationRequest) {
    if (_lastNavigationRequest.value != navigationRequest) {
      return false;
    }

    final timeSinceLastNavigation =
        DateTime.now().millisecondsSinceEpoch - _lastNavigationTimestamp.value;
    return timeSinceLastNavigation < _duplicatePreventionDelayMs;
  }

  /// Enhanced duplicate navigation prevention logic
  bool _shouldPreventDuplicateNavigation(
      String routeName, Map<String, dynamic>? arguments) {
    // If we're not on the same route, allow navigation
    if (_currentRoute.value != routeName) {
      return false;
    }

    // If both current and new arguments are empty/null, prevent duplicate
    if ((arguments == null || arguments.isEmpty) && _currentArguments.isEmpty) {
      // Silently prevent duplicate navigation (reduced logging for UX)
      return true;
    }

    // If one has arguments and the other doesn't, allow navigation
    if ((arguments == null || arguments.isEmpty) != _currentArguments.isEmpty) {
      _logNavigation(
          'Different argument state - allowing navigation to: $routeName');
      return false;
    }

    // If both have arguments, check if they're the same
    if (arguments != null &&
        arguments.isNotEmpty &&
        _currentArguments.isNotEmpty) {
      bool argumentsMatch = _areArgumentsEqual(_currentArguments, arguments);
      if (argumentsMatch) {
        _logNavigation(
            'Preventing duplicate navigation to: $routeName with same arguments');
        return true;
      } else {
        _logNavigation(
            'Same route but different arguments - allowing navigation to: $routeName');
        return false;
      }
    }

    return false;
  }

  /// Update navigation state after successful navigation
  void _updateNavigationState(
      String routeName, Map<String, dynamic>? arguments) {
    _currentRoute.value = routeName;
    _currentArguments.value = arguments ?? {};
  }

  /// Compare two argument maps for equality (deep comparison)
  bool _areArgumentsEqual(
      Map<String, dynamic> args1, Map<String, dynamic> args2) {
    if (args1.length != args2.length) return false;

    for (String key in args1.keys) {
      if (!args2.containsKey(key)) return false;

      // Handle nested maps and lists for deep comparison
      final value1 = args1[key];
      final value2 = args2[key];

      if (value1 is Map && value2 is Map) {
        if (!_areArgumentsEqual(Map<String, dynamic>.from(value1),
            Map<String, dynamic>.from(value2))) {
          return false;
        }
      } else if (value1 is List && value2 is List) {
        if (value1.length != value2.length) return false;
        for (int i = 0; i < value1.length; i++) {
          if (value1[i] != value2[i]) return false;
        }
      } else if (value1 != value2) {
        return false;
      }
    }
    return true;
  }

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
    // Only log in debug mode to reduce production noise
    if (kDebugMode) {
      debugPrint('🧭 NavigationService: $message');
    }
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
