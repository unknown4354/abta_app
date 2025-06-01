import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/auth_controller.dart';
import '../../routes/app_routes.dart';
import 'dart:async';

class SplashView extends StatefulWidget {
  const SplashView({Key? key}) : super(key: key);

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  final AuthController _authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    // Navigate after a delay
    Timer(const Duration(seconds: 2), () {
      _navigateToNextScreen();
    });
  }

  void _navigateToNextScreen() async {
    try {
      // Check if user is authenticated
      if (_authController.isAuthenticated) {
        Get.offAllNamed(Routes.HOME);
      } else {
        // Check if language is selected (you can implement this check)
        final bool languageSelected =
            true; // Replace with actual implementation

        if (languageSelected) {
          Get.offAllNamed(Routes.LOGIN);
        } else {
          Get.offAllNamed(Routes.LANGUAGE);
        }
      }
    } catch (e) {
      // If there's an error, default to login
      Get.offAllNamed(Routes.LOGIN);
    }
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
