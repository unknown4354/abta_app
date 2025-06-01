import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'services/firebase_service.dart';
import 'services/navigation_service.dart';
import 'services/auth_service.dart';
import 'services/robust_otp_service.dart';
import 'services/logout_service.dart';
import 'controllers/theme_controller.dart';
import 'controllers/auth_controller.dart';
import 'routes/app_routes.dart';
import 'routes/app_pages.dart';
import 'package:get_storage/get_storage.dart';
import 'controllers/language_controller.dart';
import 'viewmodels/auth/login_viewmodel.dart';
import 'themes/app_theme.dart';

// Custom cache manager for the app
class AppCacheManager {
  static const key = 'abtaAppCache';
  static CacheManager instance = CacheManager(
    Config(
      key,
      stalePeriod: const Duration(days: 7),
      maxNrOfCacheObjects: 100,
      repo: JsonCacheInfoRepository(databaseName: key),
      fileService: HttpFileService(),
    ),
  );
}

// Safe debug print function that only prints in debug mode
void appPrint(String message) {
  if (kDebugMode) {
    debugPrint(message);
  }
}

// Utility function to safely handle exceptions with logging
void handleError(dynamic error, [StackTrace? stackTrace]) {
  final errorMessage = error?.toString() ?? 'Unknown error';
  if (kDebugMode) {
    debugPrint('ERROR: $errorMessage');
    if (stackTrace != null) {
      debugPrint('STACK TRACE: $stackTrace');
    }
  }
}

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize GetStorage
    await GetStorage.init();

    // Initialize Firebase
    final firebaseInitialized = await FirebaseService.initialize();
    if (!firebaseInitialized) {
      handleError('Failed to initialize Firebase');
    }

    // Initialize core services
    final firebaseService = await Get.putAsync(() async => FirebaseService());
    await Get.putAsync(() async => NavigationService());

    // Initialize robust OTP service
    await Get.putAsync(() async => RobustOTPService());

    // Initialize AuthService after Firebase is ready
    final authService = AuthService();
    await authService.init();
    Get.put(authService, permanent: true);

    // Initialize controllers
    Get.put(ThemeController(), permanent: true);
    Get.put(AuthController(), permanent: true);
    Get.put(LanguageController(), permanent: true);

    // Initialize LogoutService for robust logout functionality
    Get.put(LogoutService(), permanent: true);

    runApp(const ABTAApp());
  } catch (e, stackTrace) {
    handleError(e, stackTrace);
    // Still try to run the app even if initialization fails
    runApp(const ABTAApp());
  }
}

/// Main ABTA Application Widget
///
/// This is the root widget of the application with robust navigation
/// and proper error handling.
class ABTAApp extends StatelessWidget {
  const ABTAApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (themeController) {
        return GetMaterialApp(
          title: 'ABTA',
          debugShowCheckedModeBanner: false,

          // Theme configuration
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeController.themeMode,

          // Navigation configuration
          initialRoute: AppPages.INITIAL,
          getPages: AppPages.routes,

          // Enhanced navigation settings
          defaultTransition: Transition.cupertino,
          transitionDuration: const Duration(milliseconds: 300),
          popGesture: true,
          enableLog: kDebugMode,

          // Unknown route handling
          unknownRoute: GetPage(
            name: AppRoutes.NOT_FOUND,
            page: () => const Scaffold(
              body: Center(
                child: Text('Page Not Found'),
              ),
            ),
          ),

          // Localization
          fallbackLocale: const Locale('en', 'US'),
          locale: Get.deviceLocale,
          translations: AppTranslations(),

          // Global bindings
          builder: (context, child) {
            return MediaQuery(
              // Ensure text scaling doesn't break the UI
              data: MediaQuery.of(context).copyWith(
                textScaleFactor:
                    MediaQuery.of(context).textScaleFactor.clamp(0.8, 1.2),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },

          // Error handling
          routingCallback: (routing) {
            if (kDebugMode) {
              appPrint(
                  '🧭 Navigation: ${routing?.current} -> ${routing?.previous}');
            }
          },
        );
      },
    );
  }
}

/// Application Translations
///
/// Centralized translations for the application supporting multiple languages.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': {
          'app_name': 'ABTA',
          'login': 'Login',
          'phone_number': 'Phone Number',
          'enter_phone': 'Enter your 10-digit number',
          'send_otp': 'SEND OTP',
          'verify_login': 'VERIFY & LOGIN',
          'language_preference': 'Language Preference',
          'continue': 'CONTINUE',
          'home': 'Home',
          'profile': 'Profile',
          'settings': 'Settings',
          'logout': 'Logout',
          'error': 'Error',
          'success': 'Success',
          'loading': 'Loading...',
          'retry': 'Retry',
          'cancel': 'Cancel',
          'ok': 'OK',
          'back': 'Back',
          'next': 'Next',
          'save': 'Save',
          'delete': 'Delete',
          'edit': 'Edit',
          'add': 'Add',
          'search': 'Search',
          'filter': 'Filter',
          'sort': 'Sort',
          'refresh': 'Refresh',
          'no_data': 'No data available',
          'network_error': 'Network error. Please check your connection.',
          'something_went_wrong': 'Something went wrong. Please try again.',
          'page_not_found': 'Page not found',
        },
        'hi_IN': {
          'app_name': 'एबीटीए',
          'login': 'लॉगिन',
          'phone_number': 'फोन नंबर',
          'enter_phone': 'अपना 10 अंकों का नंबर दर्ज करें',
          'send_otp': 'ओटीपी भेजें',
          'verify_login': 'सत्यापित करें और लॉगिन करें',
          'language_preference': 'भाषा वरीयता',
          'continue': 'जारी रखें',
          'home': 'घर',
          'profile': 'प्रोफ़ाइल',
          'settings': 'सेटिंग्स',
          'logout': 'लॉगआउट',
          'error': 'त्रुटि',
          'success': 'सफलता',
          'loading': 'लोड हो रहा है...',
          'retry': 'पुनः प्रयास करें',
          'cancel': 'रद्द करें',
          'ok': 'ठीक है',
          'back': 'वापस',
          'next': 'अगला',
          'save': 'सेव करें',
          'delete': 'हटाएं',
          'edit': 'संपादित करें',
          'add': 'जोड़ें',
          'search': 'खोजें',
          'filter': 'फ़िल्टर',
          'sort': 'क्रमबद्ध करें',
          'refresh': 'रिफ्रेश',
          'no_data': 'कोई डेटा उपलब्ध नहीं',
          'network_error': 'नेटवर्क त्रुटि। कृपया अपना कनेक्शन जांचें।',
          'something_went_wrong': 'कुछ गलत हुआ। कृपया पुनः प्रयास करें।',
          'page_not_found': 'पृष्ठ नहीं मिला',
        },
        // Add more languages as needed
      };
}
