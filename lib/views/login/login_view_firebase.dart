import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller_firebase.dart';
import '../../controllers/theme_controller.dart';
import '../../routes/app_routes.dart';

class LoginViewFirebase extends StatefulWidget {
  const LoginViewFirebase({Key? key}) : super(key: key);

  @override
  State<LoginViewFirebase> createState() => _LoginViewFirebaseState();
}

class _LoginViewFirebaseState extends State<LoginViewFirebase> {
  final authController = Get.find<AuthControllerFirebase>();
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
        // Use microtask to prevent focus issues
        Future.microtask(() {
          if (mounted) {
            otpFocusNodes[5].requestFocus();
            _verifyOTP();
          }
        });
        return;
      }
    }

    if (value.isNotEmpty) {
      if (index < 5) {
        // Use microtask to prevent rapid focus changes and improve responsiveness
        Future.microtask(() {
          if (mounted) {
            otpFocusNodes[index + 1].requestFocus();
          }
        });
      } else {
        Future.microtask(() {
          if (mounted) {
            otpFocusNodes[index].unfocus();
            _verifyOTP();
          }
        });
      }
    } else if (value.isEmpty && index > 0) {
      Future.microtask(() {
        if (mounted) {
          otpFocusNodes[index - 1].requestFocus();
        }
      });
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
              48,
        ),
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.08),

              // App Logo/Title
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.local_shipping,
                        size: 48,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'ABTA Transport Directory',
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                              ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Connect with verified transport professionals',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              // Welcome Text
              Text(
                'Welcome Back!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter your phone number to get started',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey.shade600,
                    ),
              ),

              const SizedBox(height: 32),

              // Phone Number Input
              Text(
                'Phone Number',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isPhoneValid ? primaryColor : Colors.grey.shade300,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        '+91',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                      ),
                    ),
                    Container(
                      height: 24,
                      width: 1,
                      color: Colors.grey.shade300,
                    ),
                    Expanded(
                      child: TextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: InputDecoration(
                          hintText: 'Enter your 10-digit mobile number',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    if (isPhoneValid)
                      Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: Icon(
                          Icons.check_circle,
                          color: primaryColor,
                          size: 20,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Send OTP Button
              Obx(() => SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: isPhoneValid && !authController.isLoading
                          ? _sendOTP
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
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
                              'Send OTP',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  )),

              const Spacer(),

              // Footer
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      Text(
                        'By continuing, you agree to our',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: () {
                              Get.toNamed(AppRoutes.TERMS_OF_SERVICE);
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Terms of Service',
                              style: TextStyle(
                                color: primaryColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            ' and ',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey.shade600,
                                    ),
                          ),
                          TextButton(
                            onPressed: () {
                              Get.toNamed(AppRoutes.PRIVACY_POLICY);
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'Privacy Policy',
                              style: TextStyle(
                                color: primaryColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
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
              48,
        ),
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // Back Button
              IconButton(
                onPressed: _goBack,
                icon: const Icon(Icons.arrow_back),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.grey.shade100,
                  foregroundColor: Colors.grey.shade700,
                ),
              ),

              const SizedBox(height: 24),

              // OTP Verification Header
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.sms,
                        size: 48,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Verify Your Phone',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'We\'ve sent a 6-digit code to',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '+91 ${authController.currentPhoneNumber}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              // OTP Input Fields
              Text(
                'Enter verification code',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (index) {
                  return Flexible(
                    child: Container(
                      width: 40,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: otpControllers[index].text.isNotEmpty
                              ? primaryColor
                              : Colors.grey.shade300,
                          width: 2,
                        ),
                      ),
                      child: TextField(
                        controller: otpControllers[index],
                        focusNode: otpFocusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          counterText: '',
                          contentPadding: EdgeInsets.zero,
                        ),
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                        onChanged: (value) => _onOtpChanged(index, value),
                        // Performance optimizations
                        enableInteractiveSelection: false,
                        enableSuggestions: false,
                        autocorrect: false,
                        autofocus: index == 0,
                        textInputAction: index == 5
                            ? TextInputAction.done
                            : TextInputAction.next,
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 24),

              // Resend OTP
              Center(
                child: canResend
                    ? TextButton(
                        onPressed: _resendOTP,
                        child: Text(
                          'Resend OTP',
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : Text(
                        'Resend OTP in ${countdown}s',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
              ),

              const SizedBox(height: 32),

              // Verify Button
              Obx(() => SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: !authController.isLoading
                          ? () {
                              final otp =
                                  otpControllers.map((c) => c.text).join();
                              if (otp.length == 6) {
                                _verifyOTP();
                              }
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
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
                              'Verify OTP',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  )),

              const Spacer(),

              // Help Text
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      Text(
                        'Didn\'t receive the code?',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _goBack,
                        child: Text(
                          'Try different number',
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
