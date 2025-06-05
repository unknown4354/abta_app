import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/auth_service_msg91.dart';
import '../controllers/auth_controller_msg91.dart';
import 'app_routes.dart';

/// Authentication Guard Middleware
///
/// This middleware ensures that protected routes are only accessible
/// to authenticated users. If a user tries to access a protected route
/// without being authenticated, they will be redirected to the login page.
class AuthGuard extends GetMiddleware {
  @override
  int? priority = 1;

  @override
  RouteSettings? redirect(String? route) {
    if (route == null) return null;

    try {
      // Try to get auth services, but handle if they're not ready
      AuthServiceMSG91? authService;
      AuthControllerMSG91? authController;

      try {
        authService = Get.find<AuthServiceMSG91>();
      } catch (e) {
        debugPrint('AuthGuard: AuthServiceMSG91 not ready yet');
      }

      try {
        authController = Get.find<AuthControllerMSG91>();
      } catch (e) {
        debugPrint('AuthGuard: AuthControllerMSG91 not ready yet');
      }

      // Check if the route requires authentication
      if (AppRoutes.protectedRoutes.contains(route)) {
        // If services aren't ready, redirect to splash to wait for initialization
        if (authService == null || authController == null) {
          debugPrint('AuthGuard: Services not ready, redirecting to splash');
          return const RouteSettings(name: AppRoutes.SPLASH);
        }

        // Check if user is authenticated
        if (!authService.isAuthenticated && !authController.isAuthenticated) {
          debugPrint(
              'AuthGuard: Redirecting to login - route $route requires authentication');
          return const RouteSettings(name: AppRoutes.LOGIN);
        }
      }

      // Check if user is already logged in and trying to access auth routes
      if (AppRoutes.authRoutes.contains(route)) {
        // If services aren't ready, allow access to auth routes
        if (authService == null || authController == null) {
          return null;
        }

        if (authService.isAuthenticated || authController.isAuthenticated) {
          debugPrint(
              'AuthGuard: Redirecting to home - user already authenticated');
          return const RouteSettings(name: AppRoutes.HOME);
        }
      }

      return null; // No redirect needed
    } catch (e) {
      debugPrint('AuthGuard: Error checking authentication - $e');
      // If there's an error with auth services, redirect to login for safety
      if (AppRoutes.protectedRoutes.contains(route)) {
        return const RouteSettings(name: AppRoutes.LOGIN);
      }
      return null;
    }
  }
}

/// Initial Route Middleware
///
/// This middleware determines the initial route based on user authentication
/// status and app state.
class InitialRouteMiddleware extends GetMiddleware {
  @override
  int? priority = 0; // Highest priority

  @override
  RouteSettings? redirect(String? route) {
    if (route == null) return null;

    try {
      // Only handle the initial route
      if (route != AppRoutes.INITIAL) {
        return null;
      }

      // Try to get auth services, but handle if they're not ready
      AuthServiceMSG91? authService;
      AuthControllerMSG91? authController;

      try {
        authService = Get.find<AuthServiceMSG91>();
      } catch (e) {
        debugPrint('InitialRouteMiddleware: AuthServiceMSG91 not ready yet');
      }

      try {
        authController = Get.find<AuthControllerMSG91>();
      } catch (e) {
        debugPrint('InitialRouteMiddleware: AuthControllerMSG91 not ready yet');
      }

      // If services aren't ready, go to splash to wait for initialization
      if (authService == null || authController == null) {
        debugPrint(
            'InitialRouteMiddleware: Services not ready, redirecting to splash');
        return const RouteSettings(name: AppRoutes.SPLASH);
      }

      // Check if this is the first time opening the app
      final isFirstTime = _isFirstTimeUser();

      if (isFirstTime) {
        debugPrint(
            'InitialRouteMiddleware: First time user - redirecting to onboarding');
        return const RouteSettings(name: AppRoutes.ONBOARDING);
      }

      // Check authentication status
      if (authService.isAuthenticated || authController.isAuthenticated) {
        debugPrint(
            'InitialRouteMiddleware: User authenticated - redirecting to home');
        return const RouteSettings(name: AppRoutes.HOME);
      } else {
        debugPrint(
            'InitialRouteMiddleware: User not authenticated - redirecting to login');
        return const RouteSettings(name: AppRoutes.LOGIN);
      }
    } catch (e) {
      debugPrint(
          'InitialRouteMiddleware: Error determining initial route - $e');
      // Fallback to splash screen
      return const RouteSettings(name: AppRoutes.SPLASH);
    }
  }

  bool _isFirstTimeUser() {
    try {
      // Check if user has completed onboarding
      // This could be stored in SharedPreferences or GetStorage
      // For now, we'll assume it's not the first time
      return false;
    } catch (e) {
      debugPrint('Error checking first time user status: $e');
      return false;
    }
  }
}

/// Error Handling Middleware
///
/// This middleware handles unknown routes and navigation errors.
class ErrorHandlingMiddleware extends GetMiddleware {
  @override
  int? priority = 99; // Lowest priority

  @override
  RouteSettings? redirect(String? route) {
    if (route == null) return null;

    // Check if route exists in our defined routes
    final allRoutes = [
      ...AppRoutes.authRoutes,
      ...AppRoutes.protectedRoutes,
      ...AppRoutes.publicRoutes,
    ];

    if (!allRoutes.contains(route)) {
      debugPrint(
          'ErrorHandlingMiddleware: Unknown route $route - redirecting to 404');
      return const RouteSettings(name: AppRoutes.NOT_FOUND);
    }

    return null;
  }
}

/// Development Tools Middleware
///
/// This middleware restricts access to development tools in production builds.
class DevToolsMiddleware extends GetMiddleware {
  @override
  int? priority = 2;

  @override
  RouteSettings? redirect(String? route) {
    if (route == null) return null;

    // Only allow dev tools in debug mode
    if (route == AppRoutes.DEV_TOOLS || route == AppRoutes.THEME_DEMO) {
      if (!_isDebugMode()) {
        debugPrint(
            'DevToolsMiddleware: Dev tools not available in release mode');
        return const RouteSettings(name: AppRoutes.HOME);
      }
    }

    return null;
  }

  bool _isDebugMode() {
    bool inDebugMode = false;
    assert(inDebugMode = true);
    return inDebugMode;
  }
}

/// Network Status Middleware
///
/// This middleware can check network connectivity and redirect to offline
/// pages when necessary.
class NetworkMiddleware extends GetMiddleware {
  @override
  int? priority = 3;

  @override
  RouteSettings? redirect(String? route) {
    if (route == null) return null;

    // For now, we'll skip network checking
    // This can be implemented later with connectivity_plus package
    return null;
  }
}
