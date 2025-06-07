import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller_msg91.dart';
import '../../controllers/theme_controller.dart';

class LoginViewMSG91 extends StatefulWidget {
  const LoginViewMSG91({Key? key}) : super(key: key);

  @override
  State<LoginViewMSG91> createState() => _LoginViewMSG91State();
}

class _LoginViewMSG91State extends State<LoginViewMSG91> {
  final authController = Get.find<AuthControllerMSG91>();
  final themeController = Get.find<ThemeController>();
  final phoneController = TextEditingController();
  final otpController = TextEditingController();

  final List<TextEditingController> otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> otpFocusNodes = List.generate(6, (_) => FocusNode());

  bool isPhoneValid = false;
  int countdown = 60;
  bool canResend = false;

  @override
  void initState() {
    super.initState();
    phoneController.addListener(_validatePhone);

    // Setup focus listeners for OTP fields
    for (int i = 0; i < 6; i++) {
      otpFocusNodes[i].addListener(() {
        if (otpFocusNodes[i].hasFocus) {
          otpControllers[i].selection = TextSelection(
            baseOffset: 0,
            extentOffset: otpControllers[i].text.length,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    otpController.dispose();
    for (var controller in otpControllers) {
      controller.dispose();
    }
    for (var focusNode in otpFocusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void _validatePhone() {
    final phone = phoneController.text.trim();
    setState(() {
      isPhoneValid = phone.length == 10 &&
          int.tryParse(phone) != null &&
          int.parse(phone[0]) >= 6;
    });
  }

  void _startCountdown() {
    setState(() {
      countdown = 60;
      canResend = false;
    });

    Future.doWhile(() async {
      if (!mounted) return false;
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() {
          countdown--;
          if (countdown <= 0) {
            canResend = true;
          }
        });
      }
      return countdown > 0;
    });
  }

  void _onOtpChanged(int index, String value) {
    if (value.length > 1) {
      // Handle pasted OTP
      final otp = value.replaceAll(RegExp(r'[^0-9]'), '');
      if (otp.length == 6) {
        for (int i = 0; i < 6; i++) {
          otpControllers[i].text = i < otp.length ? otp[i] : '';
        }
        otpFocusNodes[5].requestFocus();
        _verifyOTP();
        return;
      }
    }

    if (value.isNotEmpty) {
      if (index < 5) {
        otpFocusNodes[index + 1].requestFocus();
      } else {
        otpFocusNodes[index].unfocus();
        _verifyOTP();
      }
    } else if (value.isEmpty && index > 0) {
      otpFocusNodes[index - 1].requestFocus();
    }
  }

  void _sendOTP() async {
    if (!isPhoneValid) {
      Get.snackbar(
        'Error',
        'Please enter a valid 10-digit phone number',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return;
    }

    await authController.sendOTP(phoneController.text.trim());
    if (authController.otpSent) {
      _startCountdown();
      // Focus first OTP field
      otpFocusNodes[0].requestFocus();
    }
  }

  void _verifyOTP() async {
    final otp = otpControllers.map((c) => c.text).join();
    if (otp.length == 6) {
      await authController.verifyOTP(otp);
    }
  }

  void _resendOTP() async {
    if (!canResend) return;

    await authController.resendOTP();
    if (authController.otpSent) {
      _startCountdown();
      // Clear OTP fields
      for (var controller in otpControllers) {
        controller.clear();
      }
      otpFocusNodes[0].requestFocus();
    }
  }

  void _goBack() {
    authController.resetOTPState();
    for (var controller in otpControllers) {
      controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = themeController.isDarkMode;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Obx(() => authController.otpSent
              ? _buildOTPScreen(context, isDark, primaryColor)
              : _buildPhoneScreen(context, isDark, primaryColor)),
        ),
      ),
    );
  }

  Widget _buildPhoneScreen(
      BuildContext context, bool isDark, Color primaryColor) {
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height -
              MediaQuery.of(context).padding.top -
              MediaQuery.of(context).padding.bottom -
              48, // Account for SafeArea and padding
        ),
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Responsive top spacing
              SizedBox(height: MediaQuery.of(context).size.height * 0.08),

              // App Logo/Title
              Center(
                child: Text(
                  'ABTA',
                  style: TextStyle(
                    fontSize: MediaQuery.of(context).size.height * 0.055,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                    letterSpacing: 2,
                  ),
                ),
              ),

              // Responsive spacing
              SizedBox(height: MediaQuery.of(context).size.height * 0.06),

              // Welcome Text
              Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Enter your phone number to continue',
                style: TextStyle(
                  fontSize: 16,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),

              // Responsive spacing
              SizedBox(height: MediaQuery.of(context).size.height * 0.04),

              // Phone Input Section
              Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isPhoneValid
                        ? Colors.green
                        : (isDark ? Colors.grey[600]! : Colors.grey[300]!),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 18),
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(
                            color:
                                isDark ? Colors.grey[600]! : Colors.grey[300]!,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            '🇮🇳',
                            style: TextStyle(fontSize: 20),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '+91',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                        decoration: InputDecoration(
                          hintText: '9876543210',
                          counterText: '',
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 18),
                          hintStyle: TextStyle(
                            color: isDark ? Colors.grey[500] : Colors.grey[400],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Responsive spacing
              SizedBox(height: MediaQuery.of(context).size.height * 0.03),

              // Send OTP Button
              Obx(() => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: authController.isLoading || !isPhoneValid
                          ? null
                          : _sendOTP,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: authController.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'SEND OTP',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                    ),
                  )),

              // Flexible spacer that adapts to screen size
              SizedBox(height: MediaQuery.of(context).size.height * 0.02),

              // Use Expanded to take remaining space if available
              if (MediaQuery.of(context).size.height > 600)
                const Spacer()
              else
                SizedBox(height: MediaQuery.of(context).size.height * 0.02),

              // Security Note
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: primaryColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.security, color: primaryColor, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your phone number will be verified securely with OTP',
                        style: TextStyle(
                          fontSize: 14,
                          color: primaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom spacing that adjusts to screen size
              SizedBox(height: MediaQuery.of(context).size.height * 0.03),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOTPScreen(
      BuildContext context, bool isDark, Color primaryColor) {
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height -
              MediaQuery.of(context).padding.top -
              MediaQuery.of(context).padding.bottom -
              48, // Account for SafeArea and padding
        ),
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Responsive top spacing
              SizedBox(height: MediaQuery.of(context).size.height * 0.05),

              // Back Button
              GestureDetector(
                onTap: _goBack,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[800] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.arrow_back,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ),

              // Responsive spacing
              SizedBox(height: MediaQuery.of(context).size.height * 0.05),

              // Header
              Text(
                'Verify Phone Number',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Enter the 6-digit code sent to',
                style: TextStyle(
                  fontSize: 16,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),

              Text(
                '+91 ${phoneController.text}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),

              // Responsive spacing
              SizedBox(height: MediaQuery.of(context).size.height * 0.05),

              // OTP Input Fields
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (index) {
                  return SizedBox(
                    width: 45,
                    child: TextField(
                      controller: otpControllers[index],
                      focusNode: otpFocusNodes[index],
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color:
                                isDark ? Colors.grey[600]! : Colors.grey[300]!,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                        filled: true,
                        fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
                      ),
                      onChanged: (value) => _onOtpChanged(index, value),
                    ),
                  );
                }),
              ),

              // Responsive spacing
              SizedBox(height: MediaQuery.of(context).size.height * 0.04),

              // Verify Button
              Obx(() => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: authController.isLoading ? null : _verifyOTP,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: authController.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'VERIFY OTP',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                    ),
                  )),

              // Responsive spacing
              SizedBox(height: MediaQuery.of(context).size.height * 0.02),

              // Resend OTP Section
              Center(
                child: Column(
                  children: [
                    Text(
                      canResend
                          ? 'Didn\'t receive the code?'
                          : 'Resend code in ${countdown}s',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (canResend)
                      GestureDetector(
                        onTap: _resendOTP,
                        child: Text(
                          'RESEND OTP',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Flexible spacer that adapts to screen size
              SizedBox(height: MediaQuery.of(context).size.height * 0.02),

              // Use Expanded to take remaining space if available
              if (MediaQuery.of(context).size.height > 600)
                const Spacer()
              else
                SizedBox(height: MediaQuery.of(context).size.height * 0.02),

              // Test Mode Notice (only in debug mode)
              if (kDebugMode) // Production ready - only shows in debug
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: Colors.orange.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange, size: 20),
                      const SizedBox(height: 8),
                      Text(
                        'Test Mode: Use 123456 as OTP',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

              // Bottom spacing
              SizedBox(height: MediaQuery.of(context).size.height * 0.03),
            ],
          ),
        ),
      ),
    );
  }
}
