import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../services/navigation_service.dart';
import '../../utils/navigation_utils.dart';

class OTPVerificationView extends StatefulWidget {
  const OTPVerificationView({Key? key}) : super(key: key);

  @override
  State<OTPVerificationView> createState() => _OTPVerificationViewState();
}

class _OTPVerificationViewState extends State<OTPVerificationView> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    6,
    (_) => FocusNode(),
  );

  bool _isVerifying = false;
  final authController = Get.find<AuthController>();

  // Function reference for key listener to allow removal later
  bool Function(KeyEvent)? _keyEventListener;

  @override
  void initState() {
    super.initState();
    // Auto-focus the first field when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNodes[0]);

      // Check if there's a verification code in the clipboard
      _checkClipboardForOTP();
    });

    // Set up a single keyboard listener for backspace handling
    _keyEventListener = (KeyEvent event) {
      if (event is KeyDownEvent &&
          event.logicalKey == LogicalKeyboardKey.backspace) {
        // Find the currently focused node
        for (int i = 0; i < _focusNodes.length; i++) {
          if (_focusNodes[i].hasFocus &&
              _controllers[i].text.isEmpty &&
              i > 0) {
            _focusNodes[i - 1].requestFocus();
            break;
          }
        }
      }

      // Detect Ctrl+V for paste
      if (event is KeyDownEvent &&
          event.logicalKey == LogicalKeyboardKey.keyV &&
          HardwareKeyboard.instance.isControlPressed) {
        _pasteFromClipboard();
      }
      return false; // Return false to allow other handlers to process the event
    };

    HardwareKeyboard.instance.addHandler(_keyEventListener!);
  }

  @override
  void dispose() {
    // Remove key listener
    if (_keyEventListener != null) {
      HardwareKeyboard.instance.removeHandler(_keyEventListener!);
    }

    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  bool get _isOtpComplete {
    for (var controller in _controllers) {
      if (controller.text.isEmpty) return false;
    }
    return true;
  }

  // Handle paste functionality
  void _handlePastedData(String data) {
    // Clean the data to only keep digits
    final cleanedData = data.replaceAll(RegExp(r'[^0-9]'), '');

    // If we have enough digits for the OTP
    if (cleanedData.length >= 6) {
      // Fill each field with the corresponding digit
      for (int i = 0; i < 6 && i < cleanedData.length; i++) {
        _controllers[i].text = cleanedData[i];
      }

      // Focus the last field or unfocus if all fields are filled
      if (_controllers.every((controller) => controller.text.isNotEmpty)) {
        FocusScope.of(context).unfocus();
        // Auto-verify after paste
        _verifyOtp();
      }
    }
  }

  Future<void> _verifyOtp() async {
    final otp = _controllers.map((c) => c.text).join();
    if (otp.length != 6) {
      NavigationUtils.showErrorSnackBar(
        context,
        message: 'Please enter the 6-digit OTP',
      );
      return;
    }

    try {
      setState(() {
        _isVerifying = true;
      });

      // Verify the SMS code with Firebase
      await authController.verifyPhoneCode(otp);
    } finally {
      setState(() {
        _isVerifying = false;
      });
    }
  }

  // Check clipboard for possible OTP code
  Future<void> _checkClipboardForOTP() async {
    final clipboardData = await Clipboard.getData('text/plain');
    if (clipboardData != null && clipboardData.text != null) {
      final text = clipboardData.text!;
      // Check if clipboard contains what looks like an OTP (4-6 digits)
      final otpRegex = RegExp(r'^\d{4,6}$');
      if (otpRegex.hasMatch(text.trim())) {
        // Ask user if they want to use the code from clipboard
        final shouldPaste = await NavigationService.to.showCustomDialog<bool>(
          dialog: AlertDialog(
            title: const Text('Use code from clipboard?'),
            content: Text(
                'Would you like to use "$text" as your verification code?'),
            actions: [
              TextButton(
                onPressed: () => NavigationUtils.pop(context, false),
                child: const Text('NO'),
              ),
              TextButton(
                onPressed: () => NavigationUtils.pop(context, true),
                child: const Text('YES'),
              ),
            ],
          ),
        );

        if (shouldPaste == true) {
          _handlePastedData(text);
        }
      }
    }
  }

  // Handle paste from clipboard
  Future<void> _pasteFromClipboard() async {
    final clipboardData = await Clipboard.getData('text/plain');
    if (clipboardData != null && clipboardData.text != null) {
      _handlePastedData(clipboardData.text!);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get phone number from arguments
    final arguments = Get.arguments ?? <String, dynamic>{};
    final phoneNumber = arguments['phone'] as String? ?? '+91 9876543210';

    // Get colors from theme
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final textColor = Theme.of(context).textTheme.bodyLarge?.color ??
        (isDark ? Colors.white : Colors.black);
    final subtitleColor = isDark ? Colors.grey[400] : Colors.grey[600];
    final borderColor = isDark ? Colors.grey[700] : Colors.grey[400];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => NavigationUtils.pop(context),
        ),
        title: Text('ABTA',
            style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Text(
                'OTP Verification',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter the OTP sent to your phone',
                style: TextStyle(fontSize: 16, color: subtitleColor),
              ),
              Text(
                phoneNumber,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor),
              ),
              const SizedBox(height: 48),

              // OTP Input Fields
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  6,
                  (index) => SizedBox(
                    width: 45,
                    height: 64,
                    child: GestureDetector(
                      onLongPress: () {
                        // Show context menu with paste option on long press
                        showModalBottomSheet(
                          backgroundColor:
                              isDark ? Colors.grey[900] : Colors.white,
                          context: context,
                          builder: (context) => Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: Icon(Icons.content_paste,
                                    color: primaryColor),
                                title: Text('Paste',
                                    style: TextStyle(color: textColor)),
                                onTap: () {
                                  Navigator.pop(context);
                                  _pasteFromClipboard();
                                },
                              ),
                              ListTile(
                                leading: Icon(Icons.close, color: textColor),
                                title: Text('Cancel',
                                    style: TextStyle(color: textColor)),
                                onTap: () => Navigator.pop(context),
                              ),
                            ],
                          ),
                        );
                      },
                      child: TextFormField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          contentPadding: EdgeInsets.zero,
                          filled: isDark,
                          fillColor: isDark ? Colors.grey[800] : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: borderColor!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: borderColor),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                BorderSide(color: primaryColor, width: 2),
                          ),
                          // Add hint for paste functionality
                          hintText: index == 0 ? "•" : "",
                          hintStyle: TextStyle(
                            color: isDark ? Colors.grey[600] : Colors.grey[400],
                            fontSize: 24,
                          ),
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (value) {
                          // Check if it might be a pasted OTP
                          if (value.length > 1) {
                            _handlePastedData(value);
                            return;
                          }

                          if (value.isNotEmpty) {
                            // Auto advance to next field
                            if (index < 5) {
                              _focusNodes[index + 1].requestFocus();
                            } else {
                              // Last field filled, check if we should verify
                              if (_isOtpComplete) {
                                FocusScope.of(context).unfocus();
                                // Auto-verify when all digits are entered
                                _verifyOtp();
                              }
                            }
                          }
                        },
                        onFieldSubmitted: (_) {
                          // Handle enter key
                          if (index < 5) {
                            _focusNodes[index + 1].requestFocus();
                          } else if (_isOtpComplete) {
                            _verifyOtp();
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isOtpComplete
                        ? primaryColor
                        : (isDark ? Colors.grey[700] : Colors.grey[300]),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 2,
                  ),
                  onPressed:
                      _isOtpComplete && !_isVerifying ? _verifyOtp : null,
                  child: _isVerifying
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'VERIFY',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive OTP? ",
                    style: TextStyle(color: subtitleColor, fontSize: 16),
                  ),
                  TextButton(
                    onPressed: () {
                      // Clear all fields
                      for (var controller in _controllers) {
                        controller.clear();
                      }

                      // Refocus first field
                      FocusScope.of(context).requestFocus(_focusNodes[0]);

                      // Show "sent" message
                      NavigationUtils.showSuccessSnackBar(
                        context,
                        message:
                            'A new verification code has been sent to your phone',
                      );
                    },
                    child: Text(
                      'Resend',
                      style: TextStyle(color: primaryColor, fontSize: 16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// Helper extension for clipboard operations
extension ClipboardExt on OTPVerificationView {
  static Future<void> pasteFromClipboard(
      BuildContext context, Function(String) onPaste) async {
    final ClipboardData? clipboardData = await Clipboard.getData('text/plain');
    if (clipboardData != null && clipboardData.text != null) {
      onPaste(clipboardData.text!);
    }
  }
}
