import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller_firebase.dart';
import '../../controllers/theme_controller.dart';
import '../../models/user_type.dart';
import '../../models/registration_form_fields.dart';
import '../../widgets/multiple_role_selector.dart';
import '../../widgets/dynamic_form_field.dart';
import '../../widgets/help_widgets.dart';

class DynamicRegistrationView extends StatefulWidget {
  const DynamicRegistrationView({Key? key}) : super(key: key);

  @override
  State<DynamicRegistrationView> createState() =>
      _DynamicRegistrationViewState();
}

class _DynamicRegistrationViewState extends State<DynamicRegistrationView> {
  final authController = Get.find<AuthControllerFirebase>();
  final themeController = Get.find<ThemeController>();

  final _formKey = GlobalKey<FormState>();
  Set<UserType> selectedUserTypes = {UserType.driver};
  Map<String, dynamic> formData = {};
  String? phoneNumber;
  String? sessionId;

  @override
  void initState() {
    super.initState();

    // Get arguments passed from login
    final arguments = Get.arguments ?? <String, dynamic>{};
    phoneNumber = arguments['phoneNumber'];
    sessionId = arguments['sessionId'];

    if (phoneNumber == null || sessionId == null) {
      // If no valid session, redirect to login
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offAllNamed('/login');
      });
      return;
    }

    // Pre-fill phone number
    formData['primaryMobile'] = phoneNumber;
  }

  void _onUserTypesChanged(Set<UserType> userTypes) {
    if (userTypes != selectedUserTypes) {
      // Prevent unnecessary rebuilds by checking if there's actual change
      final hasActualChange =
          !userTypes.every((type) => selectedUserTypes.contains(type)) ||
              !selectedUserTypes.every((type) => userTypes.contains(type));

      if (hasActualChange) {
        setState(() {
          selectedUserTypes = Set.from(userTypes);
          // Clear form data except for common fields when roles change
          final commonKeys =
              RegistrationFormFields.commonFields.map((f) => f.key).toSet();

          // Preserve form data for fields that still exist in new role combination
          final newFields =
              RegistrationFormFields.getCombinedFields(selectedUserTypes);
          final newFieldKeys = newFields.map((f) => f.key).toSet();

          // Remove data for fields that no longer exist, keep common and still-relevant fields
          formData.removeWhere((key, value) =>
              !commonKeys.contains(key) && !newFieldKeys.contains(key));
        });
      }
    }
  }

  void _onFieldChanged(String key, dynamic value) {
    // Debounce field changes to prevent excessive rebuilds
    if (mounted) {
      setState(() {
        formData[key] = value;
      });
    }
  }

  bool _validateForm() {
    if (!_formKey.currentState!.validate()) return false;

    if (selectedUserTypes.isEmpty) {
      Get.snackbar(
        'Error',
        'Please select at least one role',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return false;
    }

    // Check required fields
    final combinedFields =
        RegistrationFormFields.getCombinedFields(selectedUserTypes);
    final missingFields = <String>[];

    for (final field in combinedFields) {
      if (field.isRequired) {
        final value = formData[field.key];
        if (value == null ||
            (value is String && value.trim().isEmpty) ||
            (value is List && value.isEmpty)) {
          missingFields.add(field.label);
        }
      }
    }

    if (missingFields.isNotEmpty) {
      Get.snackbar(
        'Missing Required Fields',
        'Please fill: ${missingFields.join(', ')}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withOpacity(0.1),
        colorText: Colors.orange[800],
        duration: Duration(seconds: 4),
      );
      return false;
    }

    return true;
  }

  void _register() async {
    if (!_validateForm()) return;

    // Add role information to form data
    formData['userRoles'] =
        selectedUserTypes.map((type) => type.toString()).toList();
    formData['primaryRole'] = selectedUserTypes.first.toString();

    await authController.registerUser(
      name: formData['fullName'] ?? '',
      email: formData['email'] ?? '',
      userType:
          selectedUserTypes.first, // Primary role for backward compatibility
      specificFields: formData,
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
          'Smart Registration',
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.help_outline, color: primaryColor),
            onPressed: () {
              _showHelpDialog();
            },
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    // Phone Verification Success Message
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: Colors.green.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle,
                              color: Colors.green, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Phone Verified Successfully!',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                Text(
                                  '+91 $phoneNumber',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Header
                    Text(
                      'Smart Registration',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'One form that adapts to your roles',
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Smart Form Explanation
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: primaryColor.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.auto_awesome,
                              color: primaryColor, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Smart Form Logic',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                                Text(
                                  'This form combines fields based on your selected roles and avoids duplicate questions.',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: primaryColor.withOpacity(0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Role Selection
                    MultipleRoleSelector(
                      selectedRoles: selectedUserTypes,
                      onRolesChanged: _onUserTypesChanged,
                      title: 'Select Your Roles',
                      helpText:
                          'Choose all roles that apply to you. The form will intelligently combine relevant fields.',
                      allowMultiple: true,
                    ),

                    const SizedBox(height: 32),

                    // Dynamic Form Sections
                    if (selectedUserTypes.isNotEmpty)
                      ..._buildFormSections(isDark),

                    const SizedBox(height: 40),

                    // Register Button (moved to bottom nav)
                    Obx(() => SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed:
                                authController.isLoading ? null : _register,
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
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.auto_awesome),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Complete Smart Registration',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        )),

                    // Extra bottom padding
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildFormSections(bool isDark) {
    final groupedFields =
        RegistrationFormFields.getGroupedFields(selectedUserTypes);
    final widgets = <Widget>[];

    for (final entry in groupedFields.entries) {
      final sectionTitle = entry.key;
      final fields = entry.value;

      if (fields.isEmpty) continue;

      // Section Header
      widgets.add(
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Theme.of(context).colorScheme.primary.withOpacity(0.1),
                Theme.of(context).colorScheme.primary.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getSectionIcon(sectionTitle),
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  sectionTitle,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              Text(
                '${fields.length} fields',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      );

      // Section Fields
      for (int i = 0; i < fields.length; i++) {
        final field = fields[i];
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: DynamicFormField(
              config: field,
              formData: formData,
              onChanged: _onFieldChanged,
              isDark: isDark,
            ),
          ),
        );
      }

      // Add spacing between sections
      widgets.add(const SizedBox(height: 20));
    }

    return widgets;
  }

  IconData _getSectionIcon(String sectionTitle) {
    if (sectionTitle.contains('Base Section')) return Icons.foundation;
    if (sectionTitle.contains('Driver')) return Icons.engineering;
    if (sectionTitle.contains('Fleet Owner')) return Icons.business;
    if (sectionTitle.contains('Broker')) return Icons.handshake;
    if (sectionTitle.contains('Transporter')) return Icons.local_shipping;
    return Icons.info;
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.help_outline,
                color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text('Smart Registration Help'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How it works:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('• Select one or multiple roles'),
            Text('• Form shows only relevant fields'),
            Text('• Common fields are never repeated'),
            Text('• Smart logic combines fields intelligently'),
            const SizedBox(height: 16),
            Text(
              'Example:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('If you select both Driver and Fleet Owner:'),
            Text('• Common fields: Name, Phone, Address'),
            Text('• Driver specific: License, Experience'),
            Text('• Fleet Owner: Business details, Fleet size'),
            Text('• Shared fields appear only once'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Got it'),
          ),
        ],
      ),
    );
  }
}
