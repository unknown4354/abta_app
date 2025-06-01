import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/firebase_service.dart';
import '../../routes/app_pages.dart';
import '../../routes/app_routes.dart';

class LoginView extends GetView<LoginViewModel> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: controller.phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  hintText: 'Enter your phone number',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => controller.sendOTP(),
                child: const Text('Send OTP'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginViewModel extends GetxController {
  final TextEditingController phoneController = TextEditingController();
  final FirebaseService _firebaseService = Get.find<FirebaseService>();

  @override
  void onClose() {
    phoneController.dispose();
    super.onClose();
  }

  Future<void> sendOTP() async {
    try {
      await _firebaseService.sendOTP(phoneController.text);
      Get.toNamed(Routes.VERIFY_OTP);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }
}
