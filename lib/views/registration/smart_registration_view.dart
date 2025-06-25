import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller_firebase.dart';
import '../../controllers/theme_controller.dart';
import '../../models/user_type.dart';
import '../../models/smart_registration_form_fields.dart';
import '../../widgets/smart_form_field.dart';
import '../../widgets/deduplication_info_widget.dart';
import '../../routes/app_routes.dart';
import '../../services/firebase_auth_service.dart';

class SmartRegistrationView extends StatefulWidget {
  const SmartRegistrationView({Key? key}) : super(key: key);

  @override
  State<SmartRegistrationView> createState() => _SmartRegistrationViewState();
}

class _SmartRegistrationViewState extends State<SmartRegistrationView> {
  final authController = Get.find<AuthControllerFirebase>();
  final themeController = Get.find<ThemeController>();

  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {};
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focusNodes = {};

  List<UserType> selectedRoles = [];
  List<FormFieldConfig> formFields = [];
  Map<String, List<FormFieldConfig>> groupedFields = {};

  @override
  void initState() {
    super.initState();

    // Get selected roles from arguments
    final arguments = Get.arguments as Map<String, dynamic>?;
    selectedRoles = List<UserType>.from(arguments?['selectedRoles'] ?? []);

    if (selectedRoles.isEmpty) {
      // If no roles selected, go back to role selection
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.back();
      });
      return;
    }

    _initializeForm();
  }

  void _initializeForm() {
    // Only get common fields for Page 1 (Basic Details)
    formFields = SmartRegistrationFormFields.commonFields;

    // Group only common fields
    groupedFields = {
      '✅ Basic Information': formFields,
    };

    // Clear existing controllers and focus nodes safely
    _disposeControllers();

    // Initialize controllers and focus nodes for common fields only
    for (final field in formFields) {
      if (field.type != FormFieldType.image &&
          field.type != FormFieldType.yesNo &&
          field.type != FormFieldType.multiSelect &&
          field.type != FormFieldType.compactMultiSelect &&
          field.type != FormFieldType.dropdown &&
          field.type != FormFieldType.radio) {
        // Create unique controller and focus node
        _controllers[field.key] = TextEditingController();
        _focusNodes[field.key] = FocusNode();

        // Add listener to prevent focus jumping
        _focusNodes[field.key]!.addListener(() {
          if (mounted) {
            setState(() {}); // Safe state update only when mounted
          }
        });
      } else if (field.type == FormFieldType.compactMultiSelect) {
        // Initialize empty list for compact multi-select fields
        _formData[field.key] = <String>[];
      }
    }

    // Pre-fill phone number from OTP verification
    if (_controllers.containsKey('phoneNumber')) {
      _controllers['phoneNumber']!.text =
          authController.currentPhoneNumber ?? '';
    }
  }

  void _disposeControllers() {
    // Safely dispose existing controllers and focus nodes
    for (final controller in _controllers.values) {
      try {
        controller.dispose();
      } catch (e) {
        // Ignore disposal errors for already disposed controllers
      }
    }
    for (final focusNode in _focusNodes.values) {
      try {
        focusNode.dispose();
      } catch (e) {
        // Ignore disposal errors for already disposed focus nodes
      }
    }
    _controllers.clear();
    _focusNodes.clear();
  }

  @override
  void dispose() {
    // Dispose controllers and focus nodes safely
    _disposeControllers();
    super.dispose();
  }

  void _onFieldChanged(String key, dynamic value) {
    if (mounted) {
      // Special handling for fields that are prone to jumping
      if (key == 'gstNumber' ||
          key == 'panNumber' ||
          key == 'businessAddress') {
        // Debounce these fields more aggressively to prevent rebuilds
        Future.delayed(const Duration(milliseconds: 150), () {
          if (mounted) {
            setState(() {
              _formData[key] = value;
            });
          }
        });
      } else {
        setState(() {
          _formData[key] = value;
        });
      }
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate required image fields in basic details
    bool hasRequiredImages = true;
    String missingImageField = '';

    for (final field in formFields) {
      if (field.type == FormFieldType.image && field.isRequired) {
        final imageUrl = _formData[field.key] as String?;
        if (imageUrl == null || imageUrl.isEmpty) {
          hasRequiredImages = false;
          missingImageField = field.label;
          break;
        }
      }
    }

    if (!hasRequiredImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${'please_upload'.tr} $missingImageField'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Collect basic details form data
    final Map<String, dynamic> basicData = {};

    // Add text field data (only non-empty values for optional fields)
    for (final entry in _controllers.entries) {
      final value = entry.value.text.trim();
      if (value.isNotEmpty) {
        basicData[entry.key] = value;
      }
    }

    // Add other form data (dropdowns, multi-selects, etc.)
    for (final entry in _formData.entries) {
      if (entry.value != null) {
        // For lists, only add if not empty
        if (entry.value is List && (entry.value as List).isNotEmpty) {
          basicData[entry.key] = entry.value;
        } else if (entry.value is! List) {
          basicData[entry.key] = entry.value;
        }
      }
    }

    // Add basic registration metadata
    basicData['basicDetailsCompletedAt'] = DateTime.now().toIso8601String();

    // Navigate to role-specific details page
    Get.toNamed(
      AppRoutes.ROLE_DETAILS,
      arguments: {
        'selectedRoles': selectedRoles,
        'basicData': basicData,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = themeController.isDarkMode;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : Colors.black87,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Basic Details',
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // Development mode banner
          if (kDebugMode)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              color: Colors.orange.withValues(alpha: 0.2),
              child: Row(
                children: [
                  Icon(Icons.developer_mode,
                      color: Colors.orange[700], size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'DEV MODE: PAN & GST validation bypassed',
                      style: TextStyle(
                        color: Colors.orange[700],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Form(
                key: _formKey,
                child: CustomScrollView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  slivers: _buildSlivers(context, primaryColor),
                ),
              ),
            ),
          ),
        ],
      ),

      // Submit button
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        decoration: BoxDecoration(
          color: backgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -5),
              spreadRadius: 0,
            ),
          ],
        ),
        child: SafeArea(
          child: Obx(() => SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: !authController.isLoading ? _submitForm : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    shadowColor: primaryColor.withOpacity(0.3),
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
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.arrow_forward_rounded, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Next: Role Details',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              )),
        ),
      ),
    );
  }

  List<Widget> _buildSlivers(BuildContext context, Color primaryColor) {
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Progress indicator
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  children: [
                    // Progress bar
                    Row(
                      children: [
                        // Step 1 - Current
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: primaryColor,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Text(
                            '1',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 2,
                            color: Colors.grey.shade300,
                          ),
                        ),
                        // Step 2 - Next
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            '2',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Step labels
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Basic Details',
                            style: TextStyle(
                              fontSize: 12,
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Role Details',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Selected roles header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primaryColor.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selected Roles:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: selectedRoles.map((role) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            role.displayName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Page description
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Step 1: Fill in your basic information. Role-specific details will be requested on the next page.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Form fields
              ...groupedFields.entries.map((entry) {
                final sectionTitle = entry.key;
                final sectionFields = entry.value;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section header
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16, top: 24),
                      child: Text(
                        sectionTitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                      ),
                    ),

                    // Section fields
                    ...sectionFields.map((field) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: SmartFormField(
                          config: field,
                          controller: _controllers[field.key],
                          focusNode: _focusNodes[field.key],
                          onChanged: (value) =>
                              _onFieldChanged(field.key, value),
                          initialValue: _formData[field.key],
                        ),
                      );
                    }).toList(),
                  ],
                );
              }).toList(),

              // Extra bottom padding for the fixed button
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    ];
  }
}
