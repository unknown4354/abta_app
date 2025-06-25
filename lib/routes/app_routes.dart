/// Application Routes
///
/// This class contains all the route constants used throughout the app.
/// Routes are organized by feature for better maintainability.
abstract class AppRoutes {
  AppRoutes._();

  // Core Routes
  static const String INITIAL = '/';
  static const String SPLASH = '/splash';
  static const String ONBOARDING = '/onboarding';

  // Authentication Routes
  static const String AUTH = '/auth';
  static const String LOGIN = '/auth/login';
  static const String REGISTER = '/auth/register';
  static const String DYNAMIC_REGISTER = '/auth/dynamic-register';
  static const String VERIFY_OTP = '/auth/verify-otp';
  static const String ROBUST_OTP = '/auth/robust-otp';
  static const String ROLE_SELECTION = '/auth/role-selection';
  static const String SMART_REGISTER = '/auth/smart-register';
  static const String ROLE_DETAILS = '/auth/role-details';
  static const String FORGOT_PASSWORD = '/auth/forgot-password';

  // Main App Routes
  static const String HOME = '/home';
  static const String DASHBOARD = '/dashboard';

  // User Management Routes
  static const String PROFILE = '/profile';
  static const String EDIT_PROFILE = '/profile/edit';
  static const String FAVORITES = '/profile/favorites';
  static const String SETTINGS = '/settings';

  // Business Feature Routes
  static const String BROKERS = '/brokers';
  static const String BROKER_DETAILS = '/brokers/details';
  static const String BROKER_VERIFIED = '/brokers/verified';

  static const String TRANSPORTERS = '/transporters';
  static const String TRANSPORTER_DETAILS = '/transporters/details';
  static const String TRANSPORTER_VERIFIED = '/transporters/verified';

  static const String DRIVERS = '/drivers';
  static const String DRIVERS_SEARCH = '/drivers/search';
  static const String DRIVER_RESULTS = '/drivers/results';
  static const String DRIVER_DETAILS = '/drivers/details';
  static const String DRIVER_VERIFIED = '/drivers/verified';

  static const String FLEET_OWNERS = '/fleet-owners';
  static const String FLEET_OWNERS_SEARCH = '/fleet-owners/search';
  static const String FLEET_OWNER_DETAILS = '/fleet-owners/details';
  static const String FLEET_OWNER_VERIFIED = '/fleet-owners/verified';

  // Unified Search Route
  static const String UNIFIED_SEARCH = '/search';

  // Database Routes
  static const String USER_DATABASE = '/user-database';

  // Utility Routes
  static const String DIRECTORY = '/directory';
  static const String HELP = '/help';
  static const String ABOUT = '/about';
  static const String PRIVACY_POLICY = '/privacy-policy';
  static const String TERMS_OF_SERVICE = '/terms-of-service';

  // Developer Routes (debug only)
  static const String THEME_DEMO = '/theme-demo';
  static const String DEV_TOOLS = '/dev-tools';

  // Language and Localization
  static const String LANGUAGE = '/language';
  static const String FIRST_TIME_LANGUAGE = '/first-time-language';

  // Error Routes
  static const String NOT_FOUND = '/404';
  static const String ERROR = '/error';

  /// Get all authentication related routes
  static List<String> get authRoutes => [
        AUTH,
        LOGIN,
        REGISTER,
        DYNAMIC_REGISTER,
        VERIFY_OTP,
        ROBUST_OTP,
        ROLE_SELECTION,
        SMART_REGISTER,
        ROLE_DETAILS,
        FORGOT_PASSWORD,
      ];

  /// Get all protected routes that require authentication
  static List<String> get protectedRoutes => [
        HOME,
        DASHBOARD,
        PROFILE,
        EDIT_PROFILE,
        FAVORITES,
        SETTINGS,
        BROKERS,
        BROKER_DETAILS,
        BROKER_VERIFIED,
        TRANSPORTERS,
        TRANSPORTER_DETAILS,
        TRANSPORTER_VERIFIED,
        DRIVERS,
        DRIVERS_SEARCH,
        DRIVER_RESULTS,
        DRIVER_DETAILS,
        DRIVER_VERIFIED,
        FLEET_OWNERS,
        FLEET_OWNERS_SEARCH,
        FLEET_OWNER_DETAILS,
        FLEET_OWNER_VERIFIED,
        UNIFIED_SEARCH,
        USER_DATABASE,
        DIRECTORY,
      ];

  /// Get all public routes that don't require authentication
  static List<String> get publicRoutes => [
        INITIAL,
        SPLASH,
        ONBOARDING,
        HELP,
        ABOUT,
        PRIVACY_POLICY,
        TERMS_OF_SERVICE,
        LANGUAGE,
        FIRST_TIME_LANGUAGE,
        THEME_DEMO,
        NOT_FOUND,
        ERROR,
      ];
}

/// Legacy routes class for backward compatibility
/// TODO: Remove this after migrating all references to AppRoutes
@Deprecated('Use AppRoutes instead')
class Routes {
  static const String SPLASH = AppRoutes.SPLASH;
  static const String LANGUAGE = AppRoutes.LANGUAGE;
  static const String HOME = AppRoutes.HOME;
  static const String LOGIN = AppRoutes.LOGIN;
  static const String REGISTER = AppRoutes.REGISTER;
  static const String VERIFY_OTP = AppRoutes.VERIFY_OTP;
  static const String ROBUST_OTP = AppRoutes.ROBUST_OTP;
  static const String PROFILE = AppRoutes.PROFILE;
  static const String BROKERS = AppRoutes.BROKERS;
  static const String TRANSPORTERS = AppRoutes.TRANSPORTERS;
  static const String DIRECTORY = AppRoutes.DIRECTORY;
  static const String SETTINGS = AppRoutes.SETTINGS;
  static const String HELP = AppRoutes.HELP;
  static const String INITIAL = AppRoutes.INITIAL;
  static const String DRIVERS_SEARCH = AppRoutes.DRIVERS_SEARCH;
  static const String DRIVER_RESULTS = AppRoutes.DRIVER_RESULTS;
  static const String FLEET_OWNERS_SEARCH = AppRoutes.FLEET_OWNERS_SEARCH;
  static const String DRIVER_VERIFIED = AppRoutes.DRIVER_VERIFIED;
  static const String FLEET_OWNER_VERIFIED = AppRoutes.FLEET_OWNER_VERIFIED;
  static const String BROKER_VERIFIED = AppRoutes.BROKER_VERIFIED;
  static const String TRANSPORTER_VERIFIED = AppRoutes.TRANSPORTER_VERIFIED;
  static const String THEME_DEMO = AppRoutes.THEME_DEMO;
}
