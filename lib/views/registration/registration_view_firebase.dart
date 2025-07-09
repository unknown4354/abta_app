import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller_firebase.dart';
import '../../controllers/theme_controller.dart';
import '../../models/user_type.dart';
import '../../widgets/multiple_role_selector.dart';
import '../../routes/app_routes.dart';

class RegistrationViewFirebase extends StatefulWidget {
  const RegistrationViewFirebase({Key? key}) : super(key: key);

  @override
  State<RegistrationViewFirebase> createState() =>
      _RegistrationViewFirebaseState();
}

class _RegistrationViewFirebaseState extends State<RegistrationViewFirebase> {
  final authController = Get.find<AuthControllerFirebase>();
  final themeController = Get.find<ThemeController>();

  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();

  // Specific field controllers for different user types
  final Map<UserType, Map<String, TextEditingController>>
      specificFieldControllers = {};

  Set<UserType> selectedUserTypes = {UserType.driver};
  String? phoneNumber;
  String? selectedLocation;

  @override
  void initState() {
    super.initState();

    // Get phone number from auth controller
    phoneNumber = authController.currentPhoneNumber;

    if (phoneNumber == null || phoneNumber!.isEmpty) {
      // If no valid session, redirect to login
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Get.offAllNamed('/login');
      });
      return;
    }

    _initializeSpecificFields();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    // Dispose all controllers for all user types safely
    _disposeSpecificFieldControllers();
    super.dispose();
  }

  void _initializeSpecificFields() {
    // Clear existing controllers safely
    _disposeSpecificFieldControllers();

    // Initialize controllers for all selected user types
    for (UserType userType in selectedUserTypes) {
      specificFieldControllers[userType] = {};
      for (String field in userType.specificFields) {
        // Create controller without the unused key variable
        specificFieldControllers[userType]![field] = TextEditingController();
      }
    }
  }

  void _disposeSpecificFieldControllers() {
    // Safely dispose existing controllers
    for (var userTypeControllers in specificFieldControllers.values) {
      for (var controller in userTypeControllers.values) {
        try {
          controller.dispose();
        } catch (e) {
          // Ignore disposal errors for already disposed controllers
        }
      }
    }
    specificFieldControllers.clear();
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
          _initializeSpecificFields();
        });
      }
    }
  }

  void _register() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedUserTypes.isEmpty) {
      Get.snackbar(
        'Error',
        'Please select at least one role',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.1),
        colorText: Colors.red,
      );
      return;
    }

    // Prepare specific fields data for all selected user types
    final allSpecificFields = <String, dynamic>{};

    for (UserType userType in selectedUserTypes) {
      final userTypeControllers = specificFieldControllers[userType];
      if (userTypeControllers != null) {
        userTypeControllers.forEach((field, controller) {
          // Use userType prefix to avoid field name conflicts
          final fieldKey =
              selectedUserTypes.length > 1 ? '${userType.name}_$field' : field;
          allSpecificFields[fieldKey] = controller.text.trim();
        });
      }
    }

    // Add location to specific fields
    if (selectedLocation != null) {
      allSpecificFields['location'] = selectedLocation!;
    }

    // Add selected roles information
    allSpecificFields['userRoles'] =
        selectedUserTypes.map((type) => type.toString()).toList();

    await authController.registerUser(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      userType:
          selectedUserTypes.first, // Primary role for backward compatibility
      specificFields: allSpecificFields,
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
          'Complete Registration',
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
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

                    // Welcome Message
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
                                    color: Colors.green.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Basic Information Section
                    Text(
                      'Basic Information',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                    ),
                    const SizedBox(height: 16),

                    // Name Field
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                                              labelText: 'Full Name',
                      hintText: 'Enter your full name',
                        prefixIcon: Icon(Icons.person, color: primaryColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your full name';
                        }
                        if (value.trim().length < 2) {
                          return 'Name must be at least 2 characters';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Email Field
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                                              labelText: 'Email Address',
                      hintText: 'Enter your email address',
                        prefixIcon: Icon(Icons.email, color: primaryColor),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email address';
                        }
                        if (!value.contains('@') || !value.contains('.')) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 32),

                    // User Type Selection
                    Text(
                      'Select Your Role(s)',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Choose all roles that apply to you. You can select multiple roles.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                    const SizedBox(height: 16),

                    // Multiple Role Selector
                    MultipleRoleSelector(
                      selectedRoles: selectedUserTypes,
                      onRolesChanged: _onUserTypesChanged,
                    ),

                    const SizedBox(height: 32),

                    // Specific Fields for Each Selected User Type
                    ...selectedUserTypes.map((userType) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${userType.displayName} Information',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                          ),
                          const SizedBox(height: 16),
                          ...userType.specificFields.map((field) {
                            final controller =
                                specificFieldControllers[userType]![field]!;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: TextFormField(
                                controller: controller,
                                decoration: InputDecoration(
                                  labelText: _getFieldLabel(field),
                                  hintText: _getFieldHint(field),
                                  prefixIcon: Icon(_getFieldIcon(field),
                                      color: primaryColor),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                        color: primaryColor, width: 2),
                                  ),
                                ),
                                validator: (value) {
                                  // Some fields are required
                                  if (_isFieldRequired(field)) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'This field is required';
                                    }
                                  }
                                  return null;
                                },
                              ),
                            );
                          }).toList(),
                          const SizedBox(height: 24),
                        ],
                      );
                    }).toList(),

                    // Terms and Conditions
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.grey[800]?.withOpacity(0.5)
                            : Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                            height: 1.4,
                          ),
                          children: [
                            const TextSpan(
                              text:
                                  'By completing registration, you agree to our ',
                            ),
                            TextSpan(
                              text: 'Terms of Service',
                              style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Get.toNamed(AppRoutes.TERMS_OF_SERVICE);
                                },
                            ),
                            const TextSpan(text: ' and '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Get.toNamed(AppRoutes.PRIVACY_POLICY);
                                },
                            ),
                            const TextSpan(
                              text:
                                  '. Your information will be securely stored and used only for ABTA services.',
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Extra bottom padding for the fixed button
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Register Button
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
                  onPressed: authController.isLoading ? null : _register,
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

  String _getFieldLabel(String field) {
    switch (field.toLowerCase()) {
      case 'licenseNumber':
        return 'License Number';
      case 'vehicleNumber':
        return 'Vehicle Number';
      case 'vehicleType':
        return 'Vehicle Type';
      case 'companyName':
        return 'Company Name';
      case 'gstNumber':
        return 'GST Number';
      case 'registrationNumber':
        return 'Registration Number';
      case 'experienceYears':
        return 'Experience (Years)';
      case 'fleetSize':
        return 'Fleet Size';
      default:
        return field;
    }
  }

  String _getFieldHint(String field) {
    switch (field.toLowerCase()) {
      case 'licenseNumber':
        return 'Enter your driving license number';
      case 'vehicleNumber':
        return 'Enter your vehicle registration number';
      case 'vehicleType':
        return 'e.g., Truck, Car, Bike';
      case 'companyName':
        return 'Enter your company name';
      case 'gstNumber':
        return 'Enter GST registration number';
      case 'registrationNumber':
        return 'Enter business registration number';
      case 'experienceYears':
        return 'Years of experience in transport';
      case 'fleetSize':
        return 'Number of vehicles in your fleet';
      default:
        return 'Enter $field';
    }
  }

  IconData _getFieldIcon(String field) {
    switch (field.toLowerCase()) {
      case 'licenseNumber':
        return Icons.badge;
      case 'vehicleNumber':
      case 'vehicleType':
        return Icons.directions_car;
      case 'companyName':
        return Icons.business;
      case 'gstNumber':
      case 'registrationNumber':
        return Icons.description;
      case 'experienceYears':
        return Icons.work;
      case 'fleetSize':
        return Icons.local_shipping;
      default:
        return Icons.text_fields;
    }
  }

  String _getFieldHelp(String field) {
    switch (field.toLowerCase()) {
      case 'licenseNumber':
        return 'Your valid driving license number as issued by RTO';
      case 'vehicleNumber':
        return 'Vehicle registration number (e.g., MH01AB1234)';
      case 'vehicleType':
        return 'Type of vehicle you operate (Truck, Car, Bike, etc.)';
      case 'companyName':
        return 'Registered name of your transport company';
      case 'gstNumber':
        return 'GST registration number for your business';
      case 'registrationNumber':
        return 'Official business registration number';
      case 'experienceYears':
        return 'Total years of experience in transport sector';
      case 'fleetSize':
        return 'Total number of vehicles you own or manage';
      default:
        return 'Please enter valid $field information';
    }
  }

  bool _isFieldRequired(String field) {
    // Implement the logic to determine if a field is required based on the user type
    // This is a placeholder and should be replaced with the actual implementation
    return false;
  }
}
