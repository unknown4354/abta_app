import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller_msg91.dart';
import '../../controllers/theme_controller.dart';
import '../../models/user_type.dart';

class RegistrationViewMSG91 extends StatefulWidget {
  const RegistrationViewMSG91({Key? key}) : super(key: key);

  @override
  State<RegistrationViewMSG91> createState() => _RegistrationViewMSG91State();
}

class _RegistrationViewMSG91State extends State<RegistrationViewMSG91> {
  final authController = Get.find<AuthControllerMSG91>();
  final themeController = Get.find<ThemeController>();

  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();

  // Specific field controllers for different user types
  final Map<String, TextEditingController> specificFieldControllers = {};

  UserType selectedUserType = UserType.truckOwner;
  String? phoneNumber;
  String? sessionId;
  String? selectedLocation;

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

    _initializeSpecificFields();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    specificFieldControllers.values
        .forEach((controller) => controller.dispose());
    super.dispose();
  }

  void _initializeSpecificFields() {
    specificFieldControllers.clear();
    for (String field in selectedUserType.specificFields) {
      specificFieldControllers[field] = TextEditingController();
    }
  }

  void _onUserTypeChanged(UserType? userType) {
    if (userType != null && userType != selectedUserType) {
      setState(() {
        selectedUserType = userType;
        _initializeSpecificFields();
      });
    }
  }

  void _register() async {
    if (!_formKey.currentState!.validate()) return;

    // Prepare specific fields data
    final specificFields = <String, dynamic>{};
    specificFieldControllers.forEach((field, controller) {
      specificFields[field] = controller.text.trim();
    });

    // Add location to specific fields
    if (selectedLocation != null) {
      specificFields['location'] = selectedLocation!;
    }

    await authController.registerUser(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      userType: selectedUserType,
      specificFields: specificFields,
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Message
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 24),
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
                'Create Your Account',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Fill in your details to complete registration',
                style: TextStyle(
                  fontSize: 16,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),

              const SizedBox(height: 32),

              // Name Field
              TextFormField(
                controller: nameController,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                ),
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'Enter your full name',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Name is required';
                  }
                  if (value.trim().length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Email Field
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                ),
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'Enter your email address',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Email is required';
                  }
                  if (!GetUtils.isEmail(value.trim())) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Location Field
              DropdownButtonFormField<String>(
                value: null,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                ),
                decoration: InputDecoration(
                  labelText: 'Location',
                  hintText: 'Select your location',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
                ),
                dropdownColor: isDark ? Colors.grey[800] : Colors.white,
                items: [
                  'Mumbai, Maharashtra',
                  'Delhi, Delhi',
                  'Bangalore, Karnataka',
                  'Chennai, Tamil Nadu',
                  'Kolkata, West Bengal',
                  'Pune, Maharashtra',
                  'Ahmedabad, Gujarat',
                  'Hyderabad, Telangana',
                  'Jaipur, Rajasthan',
                  'Surat, Gujarat',
                  'Lucknow, Uttar Pradesh',
                  'Kanpur, Uttar Pradesh',
                  'Nagpur, Maharashtra',
                  'Indore, Madhya Pradesh',
                ].map((String location) {
                  return DropdownMenuItem<String>(
                    value: location,
                    child: Text(location),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  // We'll need to add a location controller
                  setState(() {
                    selectedLocation = newValue;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Location is required';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 32),

              // User Type Selection
              Text(
                'Select Your Role',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),

              const SizedBox(height: 16),

              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isDark ? Colors.grey[600]! : Colors.grey[300]!,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: UserType.values.map((userType) {
                    final isSelected = selectedUserType == userType;
                    return Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? primaryColor.withOpacity(0.1)
                            : Colors.transparent,
                        border: userType != UserType.values.last
                            ? Border(
                                bottom: BorderSide(
                                  color: isDark
                                      ? Colors.grey[600]!
                                      : Colors.grey[300]!,
                                ),
                              )
                            : null,
                      ),
                      child: RadioListTile<UserType>(
                        title: Text(
                          userType.displayName,
                          style: TextStyle(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? primaryColor
                                : (isDark ? Colors.white : Colors.black87),
                          ),
                        ),
                        value: userType,
                        groupValue: selectedUserType,
                        onChanged: _onUserTypeChanged,
                        activeColor: primaryColor,
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 32),

              // Specific Fields for Selected User Type
              if (selectedUserType.specificFields.isNotEmpty) ...[
                Text(
                  '${selectedUserType.displayName} Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                ...selectedUserType.specificFields.map((field) {
                  final controller = specificFieldControllers[field]!;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: _buildFieldInput(field, controller, isDark),
                  );
                }).toList(),
              ],

              const SizedBox(height: 40),

              // Register Button
              Obx(() => SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: authController.isLoading ? null : _register,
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
                              'COMPLETE REGISTRATION',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                    ),
                  )),

              const SizedBox(height: 20),

              // Terms and Conditions
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.grey[800]?.withOpacity(0.5)
                      : Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'By completing registration, you agree to our Terms of Service and Privacy Policy. Your information will be securely stored and used only for ABTA services.',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldInput(
      String field, TextEditingController controller, bool isDark) {
    // Check if this field should be a dropdown
    if (_isDropdownField(field)) {
      return _buildDropdownField(field, controller, isDark);
    }

    // Check if this field should be a numeric input
    if (_isNumericField(field)) {
      return _buildNumericField(field, controller, isDark);
    }

    // Default text field
    return _buildTextField(field, controller, isDark);
  }

  bool _isDropdownField(String field) {
    return [
      'Vehicle Type',
      'Vehicle Types Available',
      'Specialization',
      'Service Type',
      'Transport Type',
      'Languages Spoken'
    ].contains(field);
  }

  bool _isNumericField(String field) {
    return ['Fleet Size', 'Years of Experience', 'Vehicle Capacity']
        .contains(field);
  }

  Widget _buildDropdownField(
      String field, TextEditingController controller, bool isDark) {
    List<String> options = _getDropdownOptions(field);

    return DropdownButtonFormField<String>(
      value: controller.text.isNotEmpty ? controller.text : null,
      style: TextStyle(
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: field,
        hintText: 'Select $field',
        prefixIcon: _getIconForField(field),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
      ),
      dropdownColor: isDark ? Colors.grey[800] : Colors.white,
      items: options.map((String option) {
        return DropdownMenuItem<String>(
          value: option,
          child: Text(option),
        );
      }).toList(),
      onChanged: (String? newValue) {
        if (newValue != null) {
          controller.text = newValue;
        }
      },
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$field is required';
        }
        return null;
      },
    );
  }

  Widget _buildNumericField(
      String field, TextEditingController controller, bool isDark) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: TextStyle(
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: field,
        hintText: _getHintForField(field),
        prefixIcon: _getIconForField(field),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$field is required';
        }
        final number = int.tryParse(value.trim());
        if (number == null || number < 0) {
          return 'Please enter a valid number';
        }
        return null;
      },
    );
  }

  Widget _buildTextField(
      String field, TextEditingController controller, bool isDark) {
    return TextFormField(
      controller: controller,
      style: TextStyle(
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: field,
        hintText: _getHintForField(field),
        prefixIcon: _getIconForField(field),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$field is required';
        }
        return null;
      },
    );
  }

  List<String> _getDropdownOptions(String field) {
    switch (field) {
      case 'Vehicle Type':
        return [
          'Heavy Truck',
          'Medium Truck',
          'Light Truck',
          'Tipper',
          'Container',
          'Trailer'
        ];
      case 'Vehicle Types Available':
        return ['Heavy Truck', 'Medium Truck', 'Light Truck', 'Mixed Fleet'];
      case 'Specialization':
        return [
          'International Freight',
          'Domestic Cargo',
          'Heavy Machinery',
          'Perishables',
          'Chemical Transport'
        ];
      case 'Service Type':
        return [
          'Door-to-Door',
          'Warehouse to Warehouse',
          'Express Delivery',
          'Bulk Transport'
        ];
      case 'Transport Type':
        return [
          'General Transport',
          'Cold Chain',
          'Hazardous Materials',
          'Oversized Cargo'
        ];
      case 'Languages Spoken':
        return [
          'Hindi',
          'English',
          'Tamil',
          'Telugu',
          'Marathi',
          'Gujarati',
          'Bengali',
          'Kannada'
        ];
      default:
        return [];
    }
  }

  String _getHintForField(String field) {
    switch (field) {
      case 'Vehicle Registration Number':
        return 'e.g., MH01AB1234';
      case 'License Number':
        return 'e.g., DL12345678';
      case 'Company Name':
        return 'e.g., ABC Transport Ltd.';
      case 'Fleet Size':
        return 'Number of vehicles';
      case 'Years of Experience':
        return 'Years in the industry';
      case 'Vehicle Capacity':
        return 'Capacity in MT (e.g., 10)';
      case 'Preferred Routes':
        return 'e.g., Mumbai - Delhi';
      case 'Operating Areas':
        return 'e.g., Maharashtra, Gujarat';
      case 'Areas of Operation':
        return 'e.g., Mumbai, Pune, Delhi';
      case 'Service Areas':
        return 'e.g., Western India';
      default:
        return 'Enter your $field';
    }
  }

  Icon _getIconForField(String field) {
    switch (field.toLowerCase()) {
      case 'vehicle registration number':
        return Icon(Icons.directions_car_outlined);
      case 'license number':
      case 'broker license number':
      case 'transport license number':
        return Icon(Icons.card_membership_outlined);
      case 'vehicle type':
      case 'vehicle types available':
        return Icon(Icons.local_shipping_outlined);
      case 'company name':
        return Icon(Icons.business_outlined);
      case 'fleet size':
        return Icon(Icons.format_list_numbered_outlined);
      case 'business registration number':
        return Icon(Icons.domain_verification_outlined);
      case 'areas of operation':
      case 'operating areas':
      case 'service areas':
        return Icon(Icons.map_outlined);
      case 'years of experience':
        return Icon(Icons.timeline_outlined);
      case 'specialization':
        return Icon(Icons.business_center_outlined);
      case 'service type':
        return Icon(Icons.room_service_outlined);
      case 'transport type':
        return Icon(Icons.local_shipping_outlined);
      case 'vehicle capacity':
        return Icon(Icons.scale_outlined);
      case 'preferred routes':
        return Icon(Icons.route_outlined);
      case 'languages spoken':
        return Icon(Icons.language_outlined);
      default:
        return Icon(Icons.info_outlined);
    }
  }
}
