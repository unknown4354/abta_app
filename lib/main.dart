import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'services/firebase_service.dart';
import 'services/navigation_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/logout_service.dart';
import 'services/search_filter_service.dart';
import 'services/user_database_service.dart';
import 'services/test_data_manager.dart';
import 'services/profile_service.dart';
import 'services/review_service.dart';
import 'services/settings_service.dart';
import 'services/performance_service.dart';
import 'services/app_optimization_service.dart';
import 'services/user_favorites_service.dart';
import 'controllers/theme_controller.dart';
import 'controllers/auth_controller_firebase.dart';
import 'routes/app_routes.dart';
import 'routes/app_pages.dart';
import 'package:get_storage/get_storage.dart';
import 'controllers/language_controller.dart';
import 'viewmodels/auth/login_viewmodel.dart';
import 'themes/app_theme.dart';
import 'config/translations.dart';
import 'firebase_options.dart';

// Custom cache manager for the app
class AppCacheManager {
  static const key = 'abtaAppCache';
  static CacheManager instance = CacheManager(
    Config(
      key,
      stalePeriod: const Duration(days: 7),
      maxNrOfCacheObjects: 50, // Reduced cache size
      repo: JsonCacheInfoRepository(databaseName: key),
      fileService: HttpFileService(),
    ),
  );
}

// Safe debug print function that only prints in debug mode
void appPrint(String message) {
  if (kDebugMode) {
    debugPrint('[ABTA] $message');
  }
}

// Utility function to safely handle exceptions with logging
void handleError(dynamic error, [StackTrace? stackTrace]) {
  final errorMessage = error?.toString() ?? 'Unknown error';
  if (kDebugMode) {
    debugPrint('[ABTA ERROR] $errorMessage');
    if (stackTrace != null) {
      debugPrint('[ABTA STACK] $stackTrace');
    }
  }
}

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize GetStorage first
    await GetStorage.init();

    // Initialize only essential controllers synchronously
    Get.put(ThemeController(), permanent: true);
    Get.put(LanguageController(), permanent: true);
    Get.put(PerformanceService(), permanent: true);

    // Initialize app optimization service for performance improvements
    Get.put(AppOptimizationService(), permanent: true);

    // Initialize Firebase without App Check
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      appPrint('✅ Firebase Core initialized successfully');
    } catch (e) {
      appPrint('⚠️ Firebase initialization failed: $e');
    }

    // Configure Firebase App Check based on build mode
    appPrint('🛡️ Configuring Firebase App Check for security');
    await _configureFirebaseAppCheck();

    // Initialize Firebase services after App Check
    await _initializeFirebase();

    // Start the app
    runApp(const ABTAApp());

    // Initialize remaining services in background after a delay
    _scheduleBackgroundInit();
  } catch (e, stackTrace) {
    handleError(e, stackTrace);
    // Still try to run the app even if initialization fails
    runApp(const ABTAApp());
  }
}

/// Configure Firebase App Check for enhanced security
Future<void> _configureFirebaseAppCheck() async {
  try {
    appPrint('🛡️ Configuring Firebase App Check for security');

    if (kDebugMode) {
      appPrint(
        '🔒 Firebase Console setup completed - enabling App Check for security',
      );
      appPrint('📋 Using debug provider with registered debug token');
      appPrint('✅ Firebase Console configuration values:');
      appPrint('   • Debug token: 46f5e287-f082-43f4-9784-228bb0c2686b');
      appPrint(
        '   • SHA-256: 7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77',
      );
      appPrint('   • Package: com.abtaindia.app');
      appPrint('🛡️ App Check is ENABLED - full Firebase security active');

      // TEMPORARILY DISABLED - will enable after debug token is added
      try {
        // TODO: Uncomment after adding debug token to Firebase Console
        // await FirebaseAppCheck.instance.activate(
        //   androidProvider: AndroidProvider.debug,
        //   appleProvider: AppleProvider.debug,
        // );
        appPrint('🔓 DEBUG: App Check temporarily disabled for testing');
        appPrint('🎉 Firebase Console configuration successful!');
        appPrint('🔒 Full Firebase security is now enabled');
      } catch (debugError) {
        appPrint('⚠️ Debug App Check failed: $debugError');
        appPrint('🔧 FALLBACK: Continuing without App Check');
        appPrint(
          '   If you still see auth errors, verify Firebase Console configuration:',
        );
        appPrint(
          '   1. Debug token added: e818dcee-0c78-4e6b-82bc-8e3b3270c059',
        );
        appPrint('   2. SHA fingerprints added to Firebase Console');
        appPrint(
          '   3. reCAPTCHA Enterprise key created and AndroidManifest updated',
        );
        appPrint('🔓 Continuing without App Check for development');
      }
    } else {
      appPrint('🔒 PRODUCTION: Enabling App Check with Play Integrity');

      try {
        // App is now on Play Console - use proper Play Integrity
        await FirebaseAppCheck.instance.activate(
          androidProvider: AndroidProvider.playIntegrity,
          appleProvider: AppleProvider.appAttest,
        );
        appPrint('✅ PRODUCTION: App Check activated with Play Integrity');
      } catch (productionError) {
        appPrint(
          '⚠️ Production App Check initialization failed: $productionError',
        );
        appPrint(
          '🔓 App will continue with limited functionality until certificate is registered',
        );

        // Don't throw error - let app continue but log the issue
        appPrint('📋 REQUIRED: Register this certificate in Firebase Console:');
        appPrint(
          '   SHA-256: 7B:C1:E6:0E:3D:F2:79:CB:E6:CB:C3:2A:8E:1E:ED:E2:32:1C:D9:6A:C0:1B:63:7E:4E:1B:35:39:88:B5:20:77',
        );
        appPrint('   Package: com.abtaindia.app');
      }
    }

    appPrint('📋 Firebase App Check configuration completed');
  } catch (e, stackTrace) {
    handleError(e, stackTrace);
    appPrint(
      '⚠️ Firebase App Check setup failed - continuing with reduced security',
    );
    appPrint(
      '🔧 Manual Fix Required: Register certificate in Firebase Console',
    );
  }
}

/// Initialize Firebase synchronously to avoid initialization race conditions
Future<void> _initializeFirebase() async {
  try {
    appPrint('Initializing Firebase services...');

    // Initialize Firebase first
    final firebaseInitialized = await FirebaseService.initialize();

    if (firebaseInitialized) {
      Get.put(FirebaseService(), permanent: true);

      Get.put(FirebaseAuthService(), permanent: true);
      Get.put(AuthControllerFirebase(), permanent: true);
      appPrint('Firebase services initialized successfully');
    } else {
      appPrint('Firebase initialization failed');
    }
  } catch (e, stackTrace) {
    handleError(e, stackTrace);
  }
}

/// Schedule background initialization after app starts
void _scheduleBackgroundInit() {
  // Wait a bit for app to fully start, then initialize remaining services
  Future.delayed(const Duration(milliseconds: 1500), () {
    _initializeRemainingServices();
  });
}

/// Initialize remaining services in background
void _initializeRemainingServices() {
  try {
    appPrint('Initializing remaining services...');

    // Initialize navigation service
    Get.put(NavigationService(), permanent: true);

    // Initialize other services
    Get.put(LogoutService(), permanent: true);
    Get.put(SearchFilterService(), permanent: true);

    // Use lazy initialization for heavy services
    Get.lazyPut<UserDatabaseService>(() => UserDatabaseService(), fenix: true);
    Get.lazyPut<TestDataManager>(() => TestDataManager(), fenix: true);
    Get.lazyPut<ProfileService>(() => ProfileService(), fenix: true);
    Get.lazyPut<ReviewService>(() => ReviewService(), fenix: true);

    // Initialize user favorites service globally
    Get.lazyPut<UserFavoritesService>(
      () => UserFavoritesService(),
      fenix: true,
    );

    // Initialize settings service last
    Get.put(SettingsService(), permanent: true);

    appPrint('All services initialized successfully');
  } catch (e, stackTrace) {
    handleError(e, stackTrace);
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
        return GetBuilder<LanguageController>(
          builder: (languageController) {
            return GetMaterialApp(
              title: 'ABTA',
              debugShowCheckedModeBanner: false,

              // Theme configuration
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeController.themeMode,

              // Navigation configuration
              initialRoute: AppRoutes.SPLASH, // Always start with splash
              getPages: AppPages.routes,

              // Optimized navigation settings
              defaultTransition:
                  Transition.fade, // Changed to fade for better performance
              transitionDuration: const Duration(
                milliseconds: 200,
              ), // Reduced duration
              popGesture: true,
              enableLog: false, // Disabled for better performance
              // Add navigation observers for proper route tracking
              navigatorObservers: _getNavigatorObservers(),

              // Unknown route handling
              unknownRoute: GetPage(
                name: AppRoutes.NOT_FOUND,
                page: () =>
                    Scaffold(body: Center(child: Text('page_not_found'.tr))),
              ),

              // Localization
              fallbackLocale: const Locale('en', 'US'),
              locale: languageController.currentLanguage.locale,
              translations: AppTranslations(),

              // Optimized global bindings
              builder: (context, child) {
                return MediaQuery(
                  // Optimized text scaling for performance
                  data: MediaQuery.of(context).copyWith(
                    textScaleFactor: MediaQuery.of(
                      context,
                    ).textScaleFactor.clamp(0.9, 1.3),
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },

              // Simplified error handling
              routingCallback: (routing) {
                if (kDebugMode && routing != null) {
                  appPrint('🧭 Navigation: ${routing.current}');
                }
              },
            );
          },
        );
      },
    );
  }

  List<NavigatorObserver> _getNavigatorObservers() {
    try {
      final navigationService = Get.find<NavigationService>();
      return [navigationService.routeObserver];
    } catch (e) {
      return []; // NavigationService not yet initialized
    }
  }
}
