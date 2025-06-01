import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../viewmodels/auth/login_viewmodel.dart';
import '../../controllers/theme_service.dart';
import '../../routes/app_routes.dart';

class LoginView extends StatelessWidget {
  LoginView({Key? key}) : super(key: key);
  final LoginViewModel _viewModel = Get.find<LoginViewModel>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeService.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 60),
                const Text(
                  'ABTA',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Login',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: ThemeService.textColor,
                  ),
                ),
                const SizedBox(height: 40),
                Obx(() => _viewModel.otpSent.value
                    ? _buildOTPVerificationSection()
                    : _buildPhoneLoginSection()),
                const SizedBox(height: 30),
                Obx(() => _viewModel.errorMessage.isNotEmpty
                    ? Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _viewModel.errorMessage.value,
                          style: const TextStyle(
                            color: Colors.red,
                          ),
                        ),
                      )
                    : const SizedBox.shrink()),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Don\'t have an account? ',
                      style: TextStyle(
                        color: ThemeService.textColor,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Get.toNamed(Routes.REGISTER),
                      child: const Text(
                        'Sign Up',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneLoginSection() {
    return Column(
      children: [
        TextField(
          controller: _viewModel.phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: 'Phone Number',
            hintText: 'Enter your 10-digit phone number',
            prefixIcon: const Icon(Icons.phone),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: Obx(() => ElevatedButton(
                onPressed: _viewModel.isLoading.value
                    ? null
                    : () => _viewModel.startPhoneLogin(),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _viewModel.isLoading.value
                    ? const CircularProgressIndicator()
                    : const Text(
                        'Send OTP',
                        style: TextStyle(fontSize: 16),
                      ),
              )),
        ),
      ],
    );
  }

  Widget _buildOTPVerificationSection() {
    return Column(
      children: [
        TextField(
          controller: _viewModel.otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: InputDecoration(
            labelText: 'OTP Code',
            hintText: 'Enter 6-digit OTP',
            prefixIcon: const Icon(Icons.lock_outline),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: Obx(() => ElevatedButton(
                onPressed: _viewModel.isLoading.value
                    ? null
                    : () => _viewModel.verifyOTP(),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _viewModel.isLoading.value
                    ? const CircularProgressIndicator()
                    : const Text(
                        'Verify OTP',
                        style: TextStyle(fontSize: 16),
                      ),
              )),
        ),
        const SizedBox(height: 16),
        Obx(() => TextButton(
              onPressed: !_viewModel.canResend.value
                  ? null
                  : () => _viewModel.resendOTP(),
              child: Text(
                _viewModel.canResend.value
                    ? 'Resend OTP'
                    : 'Resend OTP in ${_viewModel.countdown.value}s',
              ),
            )),
      ],
    );
  }
}
