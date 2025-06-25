import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/auth_controller_firebase.dart';
import '../../controllers/language_controller.dart';
import '../../services/firebase_auth_service.dart';
import '../../routes/app_routes.dart';
import 'dart:async';

class SplashView extends StatefulWidget {
  const SplashView({Key? key}) : super(key: key);

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    // Navigate after a delay
    Timer(const Duration(seconds: 3), () {
      _navigateToNextScreen();
    });
  }

  void _navigateToNextScreen() async {
    try {
      // Wait for services to be initialized
      await _waitForServicesInitialization();

      // Check if this is the first time the app is being opened
      final prefs = await SharedPreferences.getInstance();
      final hasCompletedFirstLanguageSelection =
          prefs.getBool('first_language_selection_completed') ?? false;

      debugPrint(
          '🌐 First language selection completed: $hasCompletedFirstLanguageSelection');

      // If user hasn't completed first-time language selection, go to language screen
      if (!hasCompletedFirstLanguageSelection) {
        debugPrint('🌐 First time user - navigating to language selection');
        Get.offAllNamed(AppRoutes.FIRST_TIME_LANGUAGE);
        return;
      }

      // User has already selected language, check authentication
      try {
        final authService = Get.find<FirebaseAuthService>();
        final authController = Get.find<AuthControllerFirebase>();

        // Check if user is authenticated
        if (authService.isAuthenticated || authController.isAuthenticated) {
          debugPrint('✅ User authenticated, navigating to home');
          Get.offAllNamed(AppRoutes.HOME);
        } else {
          debugPrint('🔐 User not authenticated, navigating to login');
          Get.offAllNamed(AppRoutes.LOGIN);
        }
      } catch (e) {
        // Auth services not ready, go to login as fallback
        debugPrint('⚠️ Auth services not ready: $e, navigating to login');
        Get.offAllNamed(AppRoutes.LOGIN);
      }
    } catch (e) {
      // If there's any error, default to language selection for safety
      debugPrint('❌ Error in splash navigation: $e');
      Get.offAllNamed(AppRoutes.FIRST_TIME_LANGUAGE);
    }
  }

  Future<void> _waitForServicesInitialization() async {
    // Wait for essential services to be initialized with retry logic
    for (int i = 0; i < 15; i++) {
      try {
        final languageController = Get.find<LanguageController>();

        // Check if language controller is initialized (minimum requirement)
        if (languageController.isInitialized.value) {
          debugPrint('✅ Language controller initialized');
          return; // Essential services are ready
        }
      } catch (e) {
        // Services not ready yet
        debugPrint('⏳ Services not ready, attempt ${i + 1}/15');
      }

      // Wait a bit before retrying
      await Future.delayed(const Duration(milliseconds: 200));
    }

    // If we get here, proceed anyway but log warning
    debugPrint(
        '⚠️ Warning: Services may not be fully initialized, proceeding anyway');
  }

  @override
  Widget build(BuildContext context) {
    // Fallback colors in case ThemeService fails
    final primaryColor = Color(0xFF2196F3);
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final textColor =
        Theme.of(context).textTheme.bodyLarge?.color ?? Colors.grey[600];

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          // Main content
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Logo with animation
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 1000),
                    tween: Tween(begin: 0.0, end: 1.0),
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Icon(
                            Icons.local_shipping,
                            size: 60,
                            color: primaryColor,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  // App Name
                  Text(
                    'ABTA',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Subtitle
                  Text(
                    'AKHIL BHARATIYA\nTRANSPORT\nASSOCIATION',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      color: primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Loading indicator
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Loading text
                  Text(
                    'Initializing...',
                    style: TextStyle(
                      fontSize: 16,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Powered by section at bottom
          Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: Column(
              children: [
                // Divider line
                Container(
                  width: 200,
                  height: 1,
                  color: textColor?.withOpacity(0.3),
                ),
                const SizedBox(height: 20),

                // Powered by text and logo
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Powered by: ',
                      style: TextStyle(
                        fontSize: 14,
                        color: textColor?.withOpacity(0.8),
                        fontWeight: FontWeight.w400,
                      ),
                    ),

                    // Kaashi logo - temporary fallback
                    TweenAnimationBuilder<double>(
                      duration: const Duration(milliseconds: 1500),
                      tween: Tween(begin: 0.0, end: 1.0),
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: 0.7 + (0.3 * value),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: primaryColor.withOpacity(0.1),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: primaryColor,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                'K',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(width: 8),

                    Text(
                      'Kaashi Logistics LLP',
                      style: TextStyle(
                        fontSize: 14,
                        color: primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
