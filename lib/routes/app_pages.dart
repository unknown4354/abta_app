import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app_routes.dart';
import 'app_middleware.dart';

// Views
import '../views/home/home_view.dart';
import '../views/login/login_view_firebase.dart';
import '../views/registration/registration_view_firebase.dart';
import '../views/registration/dynamic_registration_view.dart';
import '../views/profile/profile_view.dart';
import '../views/splash/splash_view.dart';
import '../views/language/language_view.dart';
import '../views/directory/directory_view.dart';
import '../views/directory/unified_search_view.dart';
import '../views/directory/user_database_view.dart';
import '../views/settings/settings_view.dart';
import '../views/help/help_view.dart';
import '../views/brokers/verified_brokers_view.dart';
import '../views/transporters/verified_transporters_view.dart';
import '../views/drivers/verified_drivers_view.dart';
import '../views/drivers/verified_driver_view.dart';
import '../views/drivers/driver_details_view.dart';
import '../views/brokers/broker_details_view.dart';
import '../views/transporters/transporter_details_view.dart';
import '../views/fleet_owners/fleet_owner_details_view.dart';
import '../views/fleet_owners/verified_fleet_owners_view.dart';
import '../views/fleet_owners/verified_fleet_owner_view.dart';
import '../views/brokers/verified_broker_view.dart';
import '../views/transporters/verified_transporter_view.dart';
import '../views/drivers/driver_results_view.dart';
import '../views/theme_demo/theme_demo_view.dart';
import '../views/otp/otp_verification_view.dart';
import '../views/registration/role_selection_view.dart';
import '../views/registration/smart_registration_view.dart';
import '../views/registration/role_details_view.dart';

// Bindings
import '../bindings/home_binding.dart';
import '../bindings/auth_binding.dart';
import '../bindings/profile_binding.dart';
import '../bindings/splash_binding.dart';
import '../bindings/settings_binding.dart';
import '../bindings/transporters_binding.dart';
import '../bindings/brokers_binding.dart';
import '../bindings/directory_binding.dart';
import '../bindings/login_binding.dart';
import '../bindings/otp_binding.dart';
import '../bindings/registration_binding.dart';
import '../bindings/search_binding.dart';

// Services
import '../services/firebase_service.dart';
import '../controllers/auth_controller_firebase.dart';

/// Central Navigation Configuration
///
/// This class manages all routes and pages with proper error handling,
/// authentication guards, and robust navigation patterns.
class AppPages {
  AppPages._();

  /// Initial route - determined by middleware
  static const INITIAL = AppRoutes.INITIAL;

  /// All application routes with middleware and bindings
  static final routes = [
    // Core Routes
    GetPage(
      name: AppRoutes.INITIAL,
      page: () => _buildInitialView(),
      middlewares: [
        InitialRouteMiddleware(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
      middlewares: [ErrorHandlingMiddleware()],
    ),

    GetPage(
      name: AppRoutes.ONBOARDING,
      page: () => _buildOnboardingView(),
      middlewares: [ErrorHandlingMiddleware()],
    ),

    // Authentication Routes
    GetPage(
      name: AppRoutes.AUTH,
      page: () => _buildAuthView(),
      binding: AuthBinding(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.LOGIN,
      page: () => const LoginViewFirebase(),
      binding: LoginBinding(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.REGISTER,
      page: () => const RegistrationViewFirebase(),
      binding: RegistrationBinding(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.DYNAMIC_REGISTER,
      page: () => const DynamicRegistrationView(),
      binding: RegistrationBinding(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.VERIFY_OTP,
      page: () => _buildOTPVerificationView(),
      binding: OTPBinding(),
      middlewares: [ErrorHandlingMiddleware()],
    ),

    GetPage(
      name: AppRoutes.ROBUST_OTP,
      page: () => _buildRobustOTPView(),
      middlewares: [ErrorHandlingMiddleware()],
    ),

    GetPage(
      name: AppRoutes.ROLE_SELECTION,
      page: () => const RoleSelectionView(),
      middlewares: [ErrorHandlingMiddleware()],
    ),

    GetPage(
      name: AppRoutes.SMART_REGISTER,
      page: () => const SmartRegistrationView(),
      binding: RegistrationBinding(),
      middlewares: [
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.ROLE_DETAILS,
      page: () => const RoleDetailsView(),
      binding: RegistrationBinding(),
      middlewares: [
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.FORGOT_PASSWORD,
      page: () => _buildForgotPasswordView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    // Protected Main App Routes
    GetPage(
      name: AppRoutes.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.DASHBOARD,
      page: () => _buildDashboardView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    // User Management Routes
    GetPage(
      name: AppRoutes.PROFILE,
      page: () => ProfileView(),
      binding: ProfileBinding(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.EDIT_PROFILE,
      page: () => _buildEditProfileView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.SETTINGS,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    // Business Feature Routes - Brokers
    GetPage(
      name: AppRoutes.BROKERS,
      page: () => const VerifiedBrokersView(),
      binding: BrokersBinding(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.BROKER_DETAILS,
      page: () => _buildBrokerDetailsView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.BROKER_VERIFIED,
      page: () => const VerifiedBrokerView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    // Business Feature Routes - Transporters
    GetPage(
      name: AppRoutes.TRANSPORTERS,
      page: () => const VerifiedTransportersView(),
      binding: TransportersBinding(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.TRANSPORTER_DETAILS,
      page: () => _buildTransporterDetailsView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.TRANSPORTER_VERIFIED,
      page: () => const VerifiedTransporterView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    // Business Feature Routes - Drivers
    GetPage(
      name: AppRoutes.DRIVERS,
      page: () => _buildDriversView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.DRIVERS_SEARCH,
      page: () => const VerifiedDriversView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.DRIVER_RESULTS,
      page: () => const DriverResultsView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.DRIVER_DETAILS,
      page: () => _buildDriverDetailsView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.DRIVER_VERIFIED,
      page: () => const VerifiedDriverView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    // Business Feature Routes - Fleet Owners
    GetPage(
      name: AppRoutes.FLEET_OWNERS,
      page: () => _buildFleetOwnersView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.FLEET_OWNERS_SEARCH,
      page: () => const VerifiedFleetOwnersView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.FLEET_OWNER_DETAILS,
      page: () => _buildFleetOwnerDetailsView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.FLEET_OWNER_VERIFIED,
      page: () => const VerifiedFleetOwnerView(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    // Utility Routes
    GetPage(
      name: AppRoutes.DIRECTORY,
      page: () => const DirectoryView(),
      binding: DirectoryBinding(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.UNIFIED_SEARCH,
      page: () => const UnifiedSearchView(),
      binding: SearchBinding(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.USER_DATABASE,
      page: () => const UserDatabaseView(),
      binding: SearchBinding(),
      middlewares: [
        AuthGuard(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.LANGUAGE,
      page: () => const LanguageView(),
      middlewares: [ErrorHandlingMiddleware()],
    ),

    GetPage(
      name: AppRoutes.HELP,
      page: () => const HelpView(),
      middlewares: [ErrorHandlingMiddleware()],
    ),

    GetPage(
      name: AppRoutes.ABOUT,
      page: () => _buildAboutView(),
      middlewares: [ErrorHandlingMiddleware()],
    ),

    GetPage(
      name: AppRoutes.PRIVACY_POLICY,
      page: () => _buildPrivacyPolicyView(),
      middlewares: [ErrorHandlingMiddleware()],
    ),

    GetPage(
      name: AppRoutes.TERMS_OF_SERVICE,
      page: () => _buildTermsOfServiceView(),
      middlewares: [ErrorHandlingMiddleware()],
    ),

    // Developer Routes
    GetPage(
      name: AppRoutes.THEME_DEMO,
      page: () => const ThemeDemoView(),
      middlewares: [
        DevToolsMiddleware(),
        ErrorHandlingMiddleware(),
      ],
    ),

    GetPage(
      name: AppRoutes.DEV_TOOLS,
      page: () => _buildDevToolsView(),
      middlewares: [
        DevToolsMiddleware(),
        ErrorHandlingMiddleware(),
      ],
    ),

    // Error Routes
    GetPage(
      name: AppRoutes.NOT_FOUND,
      page: () => _build404View(),
    ),

    GetPage(
      name: AppRoutes.ERROR,
      page: () => _buildErrorView(),
    ),
  ];

  // Page builders with error handling

  static Widget _buildInitialView() {
    return FutureBuilder(
      future: _determineInitialRoute(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashView();
        }

        if (snapshot.hasError) {
          debugPrint('Error determining initial route: ${snapshot.error}');
          return const LoginViewFirebase();
        }

        return snapshot.data ?? const LoginViewFirebase();
      },
    );
  }

  static Future<Widget> _determineInitialRoute() async {
    try {
      // Wait for services to initialize
      await Future.delayed(const Duration(milliseconds: 500));

      final authService = Get.find<FirebaseService>();
      final authController = Get.find<AuthControllerFirebase>();

      if (authService.user.value != null || authController.isAuthenticated) {
        return const HomeView();
      } else {
        return const LoginViewFirebase();
      }
    } catch (e) {
      debugPrint('Error in _determineInitialRoute: $e');
      return const LoginViewFirebase();
    }
  }

  static Widget _buildOnboardingView() {
    return const Scaffold(
      body: Center(
        child: Text('Onboarding View - To be implemented'),
      ),
    );
  }

  static Widget _buildAuthView() {
    return const LoginViewFirebase();
  }

  static Widget _buildOTPVerificationView() {
    return const OTPVerificationView();
  }

  static Widget _buildRobustOTPView() {
    return const Scaffold(
      body: Center(
        child: Text('Robust OTP View - To be implemented'),
      ),
    );
  }

  static Widget _buildForgotPasswordView() {
    return const Scaffold(
      body: Center(
        child: Text('Forgot Password View - To be implemented'),
      ),
    );
  }

  static Widget _buildDashboardView() {
    return const HomeView(); // For now, use HomeView
  }

  static Widget _buildEditProfileView() {
    return const Scaffold(
      body: Center(
        child: Text('Edit Profile View - To be implemented'),
      ),
    );
  }

  static Widget _buildBrokerDetailsView() {
    return const BrokerDetailsView();
  }

  static Widget _buildTransporterDetailsView() {
    return const TransporterDetailsView();
  }

  static Widget _buildDriversView() {
    return const VerifiedDriversView();
  }

  static Widget _buildDriverDetailsView() {
    return const DriverDetailsView();
  }

  static Widget _buildFleetOwnersView() {
    return const VerifiedFleetOwnersView();
  }

  static Widget _buildFleetOwnerDetailsView() {
    return const FleetOwnerDetailsView();
  }

  static Widget _buildAboutView() {
    return const Scaffold(
      body: Center(
        child: Text('About View - To be implemented'),
      ),
    );
  }

  static Widget _buildPrivacyPolicyView() {
    return const Scaffold(
      body: Center(
        child: Text('Privacy Policy View - To be implemented'),
      ),
    );
  }

  static Widget _buildTermsOfServiceView() {
    return const Scaffold(
      body: Center(
        child: Text('Terms of Service View - To be implemented'),
      ),
    );
  }

  static Widget _buildDevToolsView() {
    return const Scaffold(
      body: Center(
        child: Text('Dev Tools View - To be implemented'),
      ),
    );
  }

  static Widget _build404View() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Page Not Found'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 100,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Page Not Found',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'The page you are looking for does not exist.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 24),
            // Add a button to go back to home
          ],
        ),
      ),
    );
  }

  static Widget _buildErrorView() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error,
              size: 100,
              color: Colors.red,
            ),
            SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'Please try again later.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
