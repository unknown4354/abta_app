import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/auth_controller_firebase.dart';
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

      // Get auth services
      final authService = Get.find<FirebaseAuthService>();
      final authController = Get.find<AuthControllerFirebase>();

      // Check if user is authenticated
      if (authService.isAuthenticated || authController.isAuthenticated) {
        Get.offAllNamed(AppRoutes.HOME);
      } else {
        // Check if language is selected (you can implement this check)
        final bool languageSelected =
            true; // Replace with actual implementation

        if (languageSelected) {
          Get.offAllNamed(AppRoutes.LOGIN);
        } else {
          Get.offAllNamed(AppRoutes.LANGUAGE);
        }
      }
    } catch (e) {
      // If there's an error, default to login
      debugPrint('Error in splash navigation: $e');
      Get.offAllNamed(AppRoutes.LOGIN);
    }
  }

  Future<void> _waitForServicesInitialization() async {
    // Wait for services to be initialized with retry logic
    for (int i = 0; i < 10; i++) {
      try {
        final authService = Get.find<FirebaseAuthService>();
        final authController = Get.find<AuthControllerFirebase>();

        // Check if controller is initialized
        if (authController.isInitialized) {
          return; // Services are ready
        }
      } catch (e) {
        // Services not ready yet
      }

      // Wait a bit before retrying
      await Future.delayed(const Duration(milliseconds: 200));
    }

    // If we get here, services didn't initialize properly
    debugPrint('Warning: Services may not be fully initialized');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeService.backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_shipping,
                size: 100, color: ThemeService.primaryColor),
            const SizedBox(height: 32),
            Text(
              'ABTA',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: ThemeService.primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'AKHIL BHARATIYA\nTRANSPORT\nASSOCIATION',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                color: ThemeService.primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
