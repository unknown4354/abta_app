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
import '../../utils/responsive_utils.dart';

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
    groupedFields = {'✅ Basic Information': formFields};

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
          content: Text('Please upload $missingImageField'),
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
      arguments: {'selectedRoles': selectedRoles, 'basicData': basicData},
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
          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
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
                  Icon(
                    Icons.developer_mode,
                    color: Colors.orange[700],
                    size: 16,
                  ),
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
            child: Form(
              key: _formKey,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: _buildSlivers(context, primaryColor),
              ),
            ),
          ),
        ],
      ),

      // Submit button
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
          context.responsiveSpacing(mobile: 20, tablet: 24, desktop: 28),
          context.responsiveSpacing(mobile: 12, tablet: 16, desktop: 20),
          context.responsiveSpacing(mobile: 20, tablet: 24, desktop: 28),
          context.responsiveSpacing(mobile: 20, tablet: 24, desktop: 28),
        ),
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
          child: Obx(
            () => SizedBox(
              width: double.infinity,
              height: context.responsiveButtonHeight(),
              child: ElevatedButton(
                onPressed: !authController.isLoading ? _submitForm : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: context.responsiveBorderRadius(),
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
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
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
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSlivers(BuildContext context, Color primaryColor) {
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: context.responsivePadding(
            mobile: 16,
            tablet: 20,
            desktop: 24,
          ),
          child: Column(
            children: [
              SizedBox(
                height: context.responsiveSpacing(
                  mobile: 16,
                  tablet: 20,
                  desktop: 24,
                ),
              ),

              // Progress indicator
              Container(
                margin: EdgeInsets.symmetric(
                  horizontal: context.responsiveSpacing(
                    mobile: 4,
                    tablet: 8,
                    desktop: 12,
                  ),
                ),
                child: Column(
                  children: [
                    // Progress bar
                    Row(
                      children: [
                        // Step 1 - Current
                        Container(
                          width: context.responsiveIconSize(30),
                          height: context.responsiveIconSize(30),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            borderRadius: BorderRadius.circular(
                              context.responsiveIconSize(15),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '1',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: context.responsiveFontSize(14),
                              ),
                              textAlign: TextAlign.center,
                            ),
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
                          width: context.responsiveIconSize(30),
                          height: context.responsiveIconSize(30),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(
                              context.responsiveIconSize(15),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '2',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.bold,
                                fontSize: context.responsiveFontSize(14),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: context.responsiveSpacing()),

                    // Step labels
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Basic Details',
                            style: TextStyle(
                              fontSize: context.responsiveFontSize(12),
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Role Details',
                            style: TextStyle(
                              fontSize: context.responsiveFontSize(12),
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: context.responsiveSpacing(
                  mobile: 24,
                  tablet: 32,
                  desktop: 40,
                ),
              ),

              // Selected roles header
              Container(
                width: double.infinity,
                padding: context.responsivePadding(
                  mobile: 12,
                  tablet: 16,
                  desktop: 20,
                ),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: context.responsiveBorderRadius(),
                  border: Border.all(color: primaryColor.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selected Roles:',
                      style: TextStyle(
                        fontSize: context.responsiveFontSize(16),
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(height: context.responsiveSpacing()),
                    Wrap(
                      spacing: context.responsiveSpacing(),
                      runSpacing: context.responsiveSpacing(
                        mobile: 4,
                        tablet: 6,
                        desktop: 8,
                      ),
                      children: selectedRoles.map((role) {
                        return Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.responsiveSpacing(
                              mobile: 10,
                              tablet: 12,
                              desktop: 14,
                            ),
                            vertical: context.responsiveSpacing(
                              mobile: 4,
                              tablet: 6,
                              desktop: 8,
                            ),
                          ),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            borderRadius: BorderRadius.circular(
                              context.responsiveIconSize(20),
                            ),
                          ),
                          child: Text(
                            role.displayName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: context.responsiveFontSize(12),
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: context.responsiveSpacing(
                  mobile: 20,
                  tablet: 24,
                  desktop: 28,
                ),
              ),

              // Page description
              Container(
                padding: context.responsivePadding(
                  mobile: 12,
                  tablet: 16,
                  desktop: 20,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: context.responsiveBorderRadius(),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blue,
                      size: context.responsiveIconSize(20),
                    ),
                    SizedBox(width: context.responsiveSpacing()),
                    Expanded(
                      child: Text(
                        'Step 1: Fill in your basic information. Role-specific details will be requested on the next page.',
                        style: TextStyle(
                          fontSize: context.responsiveFontSize(14),
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.visible,
                        softWrap: true,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: context.responsiveSpacing(
                  mobile: 24,
                  tablet: 32,
                  desktop: 40,
                ),
              ),

              // Form fields
              ...groupedFields.entries.map((entry) {
                final sectionTitle = entry.key;
                final sectionFields = entry.value;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section header
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: context.responsiveSpacing(
                          mobile: 12,
                          tablet: 16,
                          desktop: 20,
                        ),
                        top: context.responsiveSpacing(
                          mobile: 20,
                          tablet: 24,
                          desktop: 28,
                        ),
                      ),
                      child: Text(
                        sectionTitle,
                        style: context.responsiveTextStyle(
                          Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                        overflow: TextOverflow.visible,
                        softWrap: true,
                      ),
                    ),

                    // Section fields
                    ...sectionFields.map((field) {
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: context.responsiveSpacing(),
                        ),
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
              SizedBox(
                height: context.responsiveSpacing(
                  mobile: 100,
                  tablet: 120,
                  desktop: 140,
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }
}
