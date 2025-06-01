import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'routes/app_routes.dart';
import 'routes/app_pages.dart';
import 'bindings/splash_binding.dart';
import 'themes/app_theme.dart';
import 'controllers/theme_controller.dart';

/// Alternative App Configuration
///
/// This is kept as a fallback or alternative app configuration.
/// The main app is now in main.dart as ABTAApp.
///
/// @deprecated Use ABTAApp in main.dart instead
@Deprecated('Use ABTAApp in main.dart instead')
class App extends StatelessWidget {
  const App({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (themeController) {
        return GetMaterialApp(
          title: 'ABTA App (Legacy)',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeController.themeMode,
          initialRoute: AppRoutes.SPLASH, // Using new route system
          getPages: AppPages.routes,
          defaultTransition: Transition.fadeIn,
          transitionDuration: const Duration(milliseconds: 200),
          initialBinding: SplashBinding(),
        );
      },
    );
  }
}

/// Simple App Widget for Minimal Setup
///
/// Use this for testing or minimal app configurations
class SimpleApp extends StatelessWidget {
  const SimpleApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ABTA Simple',
      theme: AppTheme.lightTheme,
      home: const Scaffold(
        body: Center(
          child: Text(
            'ABTA App - Simple Mode',
            style: TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }
}
