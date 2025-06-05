import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/theme_service.dart';
import '../../viewmodels/otp/otp_verification_viewmodel.dart';

class OTPVerificationView extends StatelessWidget {
  const OTPVerificationView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OTPVerificationViewModel>(
      init: OTPVerificationViewModel(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: ThemeService.backgroundColor,
          appBar: AppBar(
            backgroundColor: ThemeService.backgroundColor,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: ThemeService.primaryColor,
              ),
              onPressed: () => Get.back(),
            ),
            title: Text(
              'Verify OTP',
              style: TextStyle(
                color: ThemeService.primaryColor,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 32),
                  Icon(
                    Icons.message,
                    size: 80,
                    color: ThemeService.primaryColor,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Enter Verification Code',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: ThemeService.textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'We sent a 6-digit code to your phone number',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: ThemeService.textColor.withOpacity(0.7),
                    ),
                  ),
                  if (controller.phoneNumber != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      controller.phoneNumber!,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: ThemeService.primaryColor,
                      ),
                    ),
                  ],
                  const SizedBox(height: 48),
                  // OTP Input Fields
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(6, (index) {
                      return Container(
                        width: 45,
                        height: 55,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: controller.focusNodes[index].hasFocus
                                ? ThemeService.primaryColor
                                : ThemeService.textColor.withOpacity(0.3),
                            width:
                                controller.focusNodes[index].hasFocus ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          color: ThemeService.cardColor,
                        ),
                        child: TextField(
                          controller: controller.otpControllers[index],
                          focusNode: controller.focusNodes[index],
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          maxLength: 1,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: ThemeService.textColor,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            counterText: '',
                            border: InputBorder.none,
                          ),
                          onChanged: (value) {
                            controller.onOtpChanged(index, value);
                          },
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  // Error Message
                  if (controller.errorMessage.value.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red.shade700,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              controller.errorMessage.value,
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  // Timer and Resend
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!controller.canResendOtp.value) ...[
                        Text(
                          'Resend code in ',
                          style: TextStyle(
                            color: ThemeService.textColor.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${controller.remainingTime.value}s',
                          style: TextStyle(
                            color: ThemeService.primaryColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ] else ...[
                        Text(
                          "Didn't receive the code? ",
                          style: TextStyle(
                            color: ThemeService.textColor.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: controller.resendOtp,
                          child: Text(
                            'Resend',
                            style: TextStyle(
                              color: ThemeService.primaryColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const Spacer(),
                  // Verify Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: controller.isOtpComplete.value &&
                              !controller.isVerifying.value
                          ? controller.onVerify
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ThemeService.primaryColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        disabledBackgroundColor:
                            ThemeService.primaryColor.withOpacity(0.5),
                      ),
                      child: controller.isVerifying.value
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Verify',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
