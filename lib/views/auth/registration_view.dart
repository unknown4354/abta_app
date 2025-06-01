import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_button.dart';
import '../../services/auth_service.dart';
import '../../models/user_type.dart';

class RegistrationView extends StatelessWidget {
  const RegistrationView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<RegistrationController>(
      init: RegistrationController(),
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Create Account'),
            elevation: 0,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  const Text(
                    'Join ABTA',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  CustomTextField(
                    controller: controller.nameController,
                    label: 'Full Name',
                    validator: (value) => value?.isEmpty ?? true
                        ? 'Please enter your name'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: controller.phoneController,
                    label: 'Phone Number',
                    keyboardType: TextInputType.phone,
                    enabled: !controller.otpSent,
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter your phone number';
                      }
                      if (value!.length != 10 || int.tryParse(value) == null) {
                        return 'Please enter a valid 10-digit phone number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  if (controller.otpSent) ...[
                    CustomTextField(
                      controller: controller.otpController,
                      label: 'OTP',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Please enter the OTP';
                        }
                        if (value!.length != 6 || int.tryParse(value) == null) {
                          return 'Please enter a valid 6-digit OTP';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                  const SizedBox(height: 16),
                  DropdownButtonFormField<UserType>(
                    value: controller.selectedUserType,
                    decoration: const InputDecoration(
                      labelText: 'User Type',
                      border: OutlineInputBorder(),
                    ),
                    items: UserType.values.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type.toString().split('.').last),
                      );
                    }).toList(),
                    onChanged: controller.updateUserType,
                  ),
                  const SizedBox(height: 24),
                  if (controller.errorMessage != null) ...[
                    Text(
                      controller.errorMessage!,
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                  ],
                  LoadingButton(
                    onPressed: controller.otpSent
                        ? controller.handleVerifyOTP
                        : controller.handleSendOTP,
                    isLoading: controller.isLoading,
                    label: controller.otpSent
                        ? 'Verify & Create Account'
                        : 'Send OTP',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class RegistrationController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  final authService = Get.find<AuthService>();
  final firestore = FirebaseFirestore.instance;

  bool isLoading = false;
  bool otpSent = false;
  String? errorMessage;
  UserType selectedUserType = UserType.truckOwner;

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    otpController.dispose();
    super.onClose();
  }

  void updateUserType(UserType? type) {
    if (type != null) {
      selectedUserType = type;
      update();
    }
  }

  Future<void> handleSendOTP() async {
    if (!formKey.currentState!.validate()) return;

    isLoading = true;
    errorMessage = null;
    update();

    try {
      await authService.sendOTP(phoneController.text);
      otpSent = true;
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> handleVerifyOTP() async {
    if (!formKey.currentState!.validate()) return;

    isLoading = true;
    errorMessage = null;
    update();

    try {
      await authService.verifyOTP(otpController.text);

      final user = authService.currentUser;
      if (user != null) {
        await firestore.collection('users').doc(user.uid).set({
          'name': nameController.text,
          'phoneNumber': user.phoneNumber,
          'userType': selectedUserType.toString(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      Get.offAllNamed('/home');
    } catch (e) {
      errorMessage = e.toString();
      update();
    } finally {
      isLoading = false;
      update();
    }
  }
}
