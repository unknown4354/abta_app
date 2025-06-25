import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller_firebase.dart';
import '../../controllers/theme_controller.dart';
import '../../models/user_type.dart';
import '../../models/smart_registration_form_fields.dart';
import '../../widgets/smart_form_field.dart';
import '../../services/firebase_auth_service.dart';

class RoleDetailsView extends StatefulWidget {
  const RoleDetailsView({Key? key}) : super(key: key);

  @override
  State<RoleDetailsView> createState() => _RoleDetailsViewState();
}

class _RoleDetailsViewState extends State<RoleDetailsView> {
  final authController = Get.find<AuthControllerFirebase>();
  final themeController = Get.find<ThemeController>();

  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> _formData = {};
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focusNodes = {};

  List<UserType> selectedRoles = [];
  Map<String, dynamic> basicData = {};
  List<FormFieldConfig> formFields = [];
  Map<String, List<FormFieldConfig>> groupedFields = {};

  @override
  void initState() {
    super.initState();

    // Get data from arguments
    final arguments = Get.arguments as Map<String, dynamic>?;
    selectedRoles = List<UserType>.from(arguments?['selectedRoles'] ?? []);
    basicData = Map<String, dynamic>.from(arguments?['basicData'] ?? {});

    if (selectedRoles.isEmpty) {
      // If no roles selected, go back
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.back();
      });
      return;
    }

    _initializeForm();
  }

  void _initializeForm() {
    // Get only role-specific fields (excluding common fields)
    final selectedRolesSet = selectedRoles.toSet();
    final allFields =
        SmartRegistrationFormFields.getCombinedFields(selectedRolesSet);
    final commonFieldKeys =
        SmartRegistrationFormFields.commonFields.map((f) => f.key).toSet();

    // Filter out common fields to get only role-specific fields
    formFields = allFields
        .where((field) => !commonFieldKeys.contains(field.key))
        .toList();

    // Debug: Log what fields are being shown (remove in production)
    if (kDebugMode) {
      debugPrint(
          'Role Details Page - Showing ${formFields.length} role-specific fields:');
      for (final field in formFields) {
        debugPrint('  - ${field.label} (${field.key})');
      }
    }

    // Get grouped fields but remove ALL common/basic fields sections
    final allGroupedFields =
        SmartRegistrationFormFields.getGroupedFields(selectedRolesSet);
    groupedFields = Map.from(allGroupedFields)
      ..remove('✅ Basic Information')
      ..remove('✅ Base Section – Common to All Roles')
      ..removeWhere((key, value) =>
          key.toLowerCase().contains('basic') ||
          key.toLowerCase().contains('common') ||
          key.toLowerCase().contains('base'));

    // Clear existing controllers and focus nodes safely
    _disposeControllers();

    // Initialize controllers and focus nodes for role-specific fields only
    for (final field in formFields) {
      if (field.type != FormFieldType.image &&
          field.type != FormFieldType.yesNo &&
          field.type != FormFieldType.multiSelect &&
          field.type != FormFieldType.compactMultiSelect &&
          field.type != FormFieldType.dropdown &&
          field.type != FormFieldType.radio) {
        // Create unique controller and focus node with proper key management
        final controllerKey = '${field.key}_role_details';
        _controllers[controllerKey] = TextEditingController();
        _focusNodes[controllerKey] = FocusNode();

        // Add listener to prevent focus jumping
        _focusNodes[controllerKey]!.addListener(() {
          if (mounted) {
            setState(() {}); // Safe state update only when mounted
          }
        });

        // Map the original field key to the controller key for easy access
        _controllers[field.key] = _controllers[controllerKey]!;
        _focusNodes[field.key] = _focusNodes[controllerKey]!;
      } else if (field.type == FormFieldType.compactMultiSelect) {
        // Initialize empty list for compact multi-select fields
        _formData[field.key] = <String>[];
      }
    }
  }

  void _disposeControllers() {
    // Safely dispose existing controllers and focus nodes
    final controllersToDispose = <TextEditingController>[];
    final focusNodesToDispose = <FocusNode>[];

    // Collect unique instances to avoid double disposal
    for (final controller in _controllers.values) {
      if (!controllersToDispose.contains(controller)) {
        controllersToDispose.add(controller);
      }
    }
    for (final focusNode in _focusNodes.values) {
      if (!focusNodesToDispose.contains(focusNode)) {
        focusNodesToDispose.add(focusNode);
      }
    }

    // Dispose unique instances
    for (final controller in controllersToDispose) {
      try {
        controller.dispose();
      } catch (e) {
        // Ignore disposal errors for already disposed controllers
      }
    }
    for (final focusNode in focusNodesToDispose) {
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

    // Validate required image fields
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

    // Collect role-specific form data
    final Map<String, dynamic> roleData = {};

    // Add text field data (only non-empty values for optional fields)
    for (final entry in _controllers.entries) {
      final value = entry.value.text.trim();
      if (value.isNotEmpty) {
        roleData[entry.key] = value;
      }
    }

    // Add other form data (dropdowns, multi-selects, etc.)
    for (final entry in _formData.entries) {
      if (entry.value != null) {
        // For lists, only add if not empty
        if (entry.value is List && (entry.value as List).isNotEmpty) {
          roleData[entry.key] = entry.value;
        } else if (entry.value is! List) {
          roleData[entry.key] = entry.value;
        }
      }
    }

    // Combine basic data and role-specific data
    final Map<String, dynamic> completeRegistrationData = {};
    completeRegistrationData.addAll(basicData);
    completeRegistrationData.addAll(roleData);

    // Add selected roles
    completeRegistrationData['selectedRoles'] =
        selectedRoles.map((role) => role.toString()).toList();
    completeRegistrationData['userRoles'] =
        selectedRoles.map((role) => role.name).toList();

    // Add metadata
    completeRegistrationData['registrationCompletedAt'] =
        DateTime.now().toIso8601String();
    completeRegistrationData['registrationSource'] = 'mobile_app';
    completeRegistrationData['appVersion'] = '1.0.0';

    // Register user with complete data
    await authController.registerUser(
      name: completeRegistrationData['fullName'] ?? '',
      email: completeRegistrationData['email'] ?? '',
      userType: selectedRoles.first, // Primary role for backward compatibility
      specificFields: completeRegistrationData,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = themeController.isDarkMode;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: true,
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
          'Role-Specific Details',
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
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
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
                                // Step 1 - Completed
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    height: 2,
                                    color: primaryColor,
                                  ),
                                ),
                                // Step 2 - Current
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: primaryColor,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Text(
                                    '2',
                                    style: TextStyle(
                                      color: Colors.white,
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
                                const Expanded(
                                  child: Text(
                                    'Basic Details',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.green,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    'Role Details',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: primaryColor,
                                      fontWeight: FontWeight.w600,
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
                          border:
                              Border.all(color: primaryColor.withOpacity(0.3)),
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
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: Colors.orange.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.assignment_outlined,
                                color: Colors.orange, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Step 2: Role-specific details only. Basic information was collected on the previous page.',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.orange.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Form fields or empty state
                      if (formFields.isEmpty) ...[
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: 80,
                                color: Colors.green,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'All Set!',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'No additional role-specific details are required.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        // Render grouped fields
                        ...groupedFields.entries.map((entry) {
                          final sectionTitle = entry.key;
                          final sectionFields = entry.value;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Section header
                              Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 16, top: 24),
                                child: Text(
                                  sectionTitle,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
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
                      ],

                      // Extra bottom padding for the fixed button
                      const SizedBox(height: 120),
                    ],
                  ),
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
                            Icon(Icons.check_circle, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Complete Registration',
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
}
