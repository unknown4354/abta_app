import 'user_type.dart';

/// Defines all form fields for the dynamic registration
class RegistrationFormFields {
  // Common fields that appear for all users
  static const List<FormFieldConfig> commonFields = [
    FormFieldConfig(
      key: 'fullName',
      label: 'Full Name',
      type: FormFieldType.text,
      isRequired: true,
      hint: 'Enter your full name',
      icon: 'person',
    ),
    FormFieldConfig(
      key: 'primaryMobile',
      label: 'Mobile Number (Primary)',
      type: FormFieldType.phone,
      isRequired: true,
      hint: 'Your verified mobile number',
      icon: 'phone',
      isReadOnly: true, // Already verified during OTP
    ),
    FormFieldConfig(
      key: 'alternateMobile',
      label: 'Alternate Number',
      type: FormFieldType.phone,
      isRequired: false,
      hint: 'Optional alternate contact',
      icon: 'phone_android',
    ),
    FormFieldConfig(
      key: 'email',
      label: 'Email ID',
      type: FormFieldType.email,
      isRequired: false,
      hint: 'Optional email address',
      icon: 'email',
    ),
    FormFieldConfig(
      key: 'profilePhoto',
      label: 'Profile Photo Upload',
      type: FormFieldType.image,
      isRequired: true,
      hint: 'Upload your profile photo',
      icon: 'photo_camera',
    ),
    FormFieldConfig(
      key: 'languagesSpoken',
      label: 'Languages Spoken',
      type: FormFieldType.multiSelect,
      isRequired: true,
      hint: 'Select languages you speak',
      icon: 'language',
      options: [
        'Hindi',
        'English',
        'Tamil',
        'Telugu',
        'Marathi',
        'Gujarati',
        'Bengali',
        'Kannada',
        'Malayalam',
        'Punjabi'
      ],
    ),
    FormFieldConfig(
      key: 'yearsInIndustry',
      label: 'Years in Transport Industry',
      type: FormFieldType.number,
      isRequired: true,
      hint: 'Total years of experience',
      icon: 'timeline',
    ),
    FormFieldConfig(
      key: 'howDidYouHear',
      label: 'How did you hear about us?',
      type: FormFieldType.dropdown,
      isRequired: false,
      hint: 'Select source',
      icon: 'info',
      options: [
        'Social Media',
        'Friend/Colleague',
        'Advertisement',
        'Google Search',
        'Other'
      ],
    ),
    FormFieldConfig(
      key: 'industryReference1Name',
      label: 'Industry Reference 1 - Name',
      type: FormFieldType.text,
      isRequired: true,
      hint: 'Reference contact name',
      icon: 'person_pin',
    ),
    FormFieldConfig(
      key: 'industryReference1Phone',
      label: 'Industry Reference 1 - Contact',
      type: FormFieldType.phone,
      isRequired: true,
      hint: 'Reference contact number',
      icon: 'phone',
    ),
    FormFieldConfig(
      key: 'industryReference2Name',
      label: 'Industry Reference 2 - Name',
      type: FormFieldType.text,
      isRequired: true,
      hint: 'Reference contact name',
      icon: 'person_pin',
    ),
    FormFieldConfig(
      key: 'industryReference2Phone',
      label: 'Industry Reference 2 - Contact',
      type: FormFieldType.phone,
      isRequired: true,
      hint: 'Reference contact number',
      icon: 'phone',
    ),
  ];

  // Driver specific fields
  static const List<FormFieldConfig> driverFields = [
    FormFieldConfig(
      key: 'homeAddress',
      label: 'Home Address',
      type: FormFieldType.address,
      isRequired: true,
      hint: 'Complete home address',
      icon: 'home',
    ),
    FormFieldConfig(
      key: 'aadhaarNumber',
      label: 'Aadhaar Number',
      type: FormFieldType.text,
      isRequired: true,
      hint: '12-digit Aadhaar number',
      icon: 'credit_card',
      maxLength: 12,
    ),
    FormFieldConfig(
      key: 'panNumber',
      label: 'PAN Number',
      type: FormFieldType.text,
      isRequired: false,
      hint: 'Optional PAN number',
      icon: 'credit_card',
      maxLength: 10,
    ),
    FormFieldConfig(
      key: 'drivingLicenseNumber',
      label: 'Driving License Number',
      type: FormFieldType.text,
      isRequired: true,
      hint: 'Valid driving license number',
      icon: 'card_membership',
    ),
    FormFieldConfig(
      key: 'drivingLicensePhoto',
      label: 'Upload Driving License Photo',
      type: FormFieldType.image,
      isRequired: true,
      hint: 'Clear photo of driving license',
      icon: 'photo_camera',
    ),
    FormFieldConfig(
      key: 'truckTypePreference',
      label: 'Truck Type Preference',
      type: FormFieldType.multiSelect,
      isRequired: true,
      hint: 'Select preferred truck types',
      icon: 'local_shipping',
      options: [
        // Open Body Trucks
        '17 Feet Open',
        '20 Feet Open',
        '22 Feet Open',
        '24 Feet Open',
        '10 Whl Open',
        '12 Whl Open',
        '14 Whl Open',
        '16 Whl Open',
        '18 Whl Open',

        // Closed Body Trucks
        '20 Feet Closed',
        '22 Feet Closed',
        '24 Feet Closed',
        '32 Feet Single Axle',
        '32 Feet Single Axle High Cube',
        '32 Feet Multi Axle',
        '32 Feet Multi Axle High Cube',
        '32 Feet Triple Axle',

        // Special Vehicles
        '40ft Trailer',
        '32ft Platform (SXL)',
        'Trala - 30MT',
        'Trala - 35MT',
        'Trala - 42MT',

        // Traditional Categories
        'Tipper',
        'Container',
        'Tanker'
      ],
    ),
    FormFieldConfig(
      key: 'drivingExperience',
      label: 'Years of Driving Experience',
      type: FormFieldType.number,
      isRequired: true,
      hint: 'Years of commercial driving',
      icon: 'timeline',
    ),
    FormFieldConfig(
      key: 'policeVerification',
      label: 'Open to Police Verification?',
      type: FormFieldType.yesNo,
      isRequired: true,
      hint: 'Required for some clients',
      icon: 'verified_user',
    ),
  ];

  // Fleet Owner specific fields
  static const List<FormFieldConfig> fleetOwnerFields = [
    FormFieldConfig(
      key: 'numberOfTrucks',
      label: 'Number of Trucks Owned',
      type: FormFieldType.number,
      isRequired: true,
      hint: 'Total number of vehicles',
      icon: 'format_list_numbered',
    ),
    FormFieldConfig(
      key: 'vehicleTypesOwned',
      label: 'Vehicle Types Owned',
      type: FormFieldType.multiSelect,
      isRequired: true,
      hint: 'Select all vehicle types you own',
      icon: 'local_shipping',
      options: [
        // Open Body Trucks
        '17 Feet Open',
        '20 Feet Open',
        '22 Feet Open',
        '24 Feet Open',
        '10 Whl Open',
        '12 Whl Open',
        '14 Whl Open',
        '16 Whl Open',
        '18 Whl Open',

        // Closed Body Trucks
        '20 Feet Closed',
        '22 Feet Closed',
        '24 Feet Closed',
        '32 Feet Single Axle',
        '32 Feet Single Axle High Cube',
        '32 Feet Multi Axle',
        '32 Feet Multi Axle High Cube',
        '32 Feet Triple Axle',

        // Special Vehicles
        '40ft Trailer',
        '32ft Platform (SXL)',
        'Trala - 30MT',
        'Trala - 35MT',
        'Trala - 42MT',

        // Traditional Categories
        'Tipper',
        'Container',
        'Tanker'
      ],
    ),
    FormFieldConfig(
      key: 'gstNumber',
      label: 'GST Number / Transporter ID',
      type: FormFieldType.text,
      isRequired: false,
      hint: 'Optional if under threshold',
      icon: 'domain_verification',
    ),
    FormFieldConfig(
      key: 'businessAddress',
      label: 'Business Address (Head Office)',
      type: FormFieldType.address,
      isRequired: true,
      hint: 'Complete business address',
      icon: 'business',
    ),
    FormFieldConfig(
      key: 'branchOffices',
      label: 'Branch Offices',
      type: FormFieldType.multiSelect,
      isRequired: false,
      hint: 'Select cities where you have branches',
      icon: 'location_city',
      options: [
        'Mumbai',
        'Delhi',
        'Bangalore',
        'Chennai',
        'Kolkata',
        'Pune',
        'Ahmedabad',
        'Hyderabad',
        'Jaipur',
        'Surat'
      ],
    ),
  ];

  // Broker specific fields
  static const List<FormFieldConfig> brokerFields = [
    FormFieldConfig(
      key: 'gstNumber',
      label: 'GST Number / Enrollment ID',
      type: FormFieldType.text,
      isRequired: true,
      hint: 'Mandatory GST or Enrollment ID',
      icon: 'domain_verification',
    ),
    FormFieldConfig(
      key: 'businessAddress',
      label: 'Business Address (Office)',
      type: FormFieldType.address,
      isRequired: true,
      hint: 'Complete office address',
      icon: 'business',
    ),
    FormFieldConfig(
      key: 'branchOffices',
      label: 'Branch Offices',
      type: FormFieldType.multiSelect,
      isRequired: false,
      hint: 'Select cities where you have branches',
      icon: 'location_city',
      options: [
        'Mumbai',
        'Delhi',
        'Bangalore',
        'Chennai',
        'Kolkata',
        'Pune',
        'Ahmedabad',
        'Hyderabad',
        'Jaipur',
        'Surat'
      ],
    ),
    FormFieldConfig(
      key: 'panNumber',
      label: 'PAN Number',
      type: FormFieldType.text,
      isRequired: true,
      hint: 'Required for business',
      icon: 'credit_card',
      maxLength: 10,
    ),
    FormFieldConfig(
      key: 'operatingRoutes',
      label: 'Operating Routes',
      type: FormFieldType.multiSelect,
      isRequired: true,
      hint: 'Select origin/destination cities or states',
      icon: 'route',
      options: [
        'Mumbai-Delhi',
        'Delhi-Kolkata',
        'Chennai-Bangalore',
        'Mumbai-Pune',
        'Delhi-Jaipur',
        'Ahmedabad-Mumbai'
      ],
    ),
    FormFieldConfig(
      key: 'vehicleTypesHandled',
      label: 'Types of Vehicles You Handle/Book',
      type: FormFieldType.multiSelect,
      isRequired: true,
      hint: 'Select vehicle types you handle',
      icon: 'local_shipping',
      options: [
        // Open Body Trucks
        '17 Feet Open',
        '20 Feet Open',
        '22 Feet Open',
        '24 Feet Open',
        '10 Whl Open',
        '12 Whl Open',
        '14 Whl Open',
        '16 Whl Open',
        '18 Whl Open',

        // Closed Body Trucks
        '20 Feet Closed',
        '22 Feet Closed',
        '24 Feet Closed',
        '32 Feet Single Axle',
        '32 Feet Single Axle High Cube',
        '32 Feet Multi Axle',
        '32 Feet Multi Axle High Cube',
        '32 Feet Triple Axle',

        // Special Vehicles
        '40ft Trailer',
        '32ft Platform (SXL)',
        'Trala - 30MT',
        'Trala - 35MT',
        'Trala - 42MT',

        // Traditional Categories
        'Tipper',
        'Container',
        'Tanker'
      ],
    ),
    FormFieldConfig(
      key: 'preferredClients',
      label: 'Preferred Clients (Optional)',
      type: FormFieldType.multiSelect,
      isRequired: false,
      hint: 'Type of clients you prefer',
      icon: 'business_center',
      options: ['Private', 'Corporate', 'Government'],
    ),
  ];

  // Transporter specific fields
  static const List<FormFieldConfig> transporterFields = [
    FormFieldConfig(
      key: 'ownsTrucks',
      label: 'Do you also Own Trucks?',
      type: FormFieldType.yesNo,
      isRequired: true,
      hint: 'If yes, Fleet Owner section will be included',
      icon: 'local_shipping',
    ),
    FormFieldConfig(
      key: 'operatingStates',
      label: 'Operating States',
      type: FormFieldType.multiSelect,
      isRequired: true,
      hint: 'Select states where you operate',
      icon: 'map',
      options: [
        'Maharashtra',
        'Gujarat',
        'Rajasthan',
        'Punjab',
        'Haryana',
        'Uttar Pradesh',
        'Madhya Pradesh',
        'Karnataka'
      ],
    ),
    FormFieldConfig(
      key: 'cargoTypes',
      label: 'Do You Handle FMCG / Chemicals / Hazardous Cargo?',
      type: FormFieldType.multiSelect,
      isRequired: true,
      hint: 'Select cargo types you handle',
      icon: 'inventory',
      options: [
        'FMCG',
        'Chemicals',
        'Hazardous',
        'General Cargo',
        'Perishables',
        'Electronics'
      ],
    ),
    FormFieldConfig(
      key: 'maxLoadCapacity',
      label: 'Maximum Load Capacity You Handle (Tons)',
      type: FormFieldType.number,
      isRequired: true,
      hint: 'Maximum capacity in tons',
      icon: 'scale',
    ),
  ];

  /// Get combined fields for selected roles with smart deduplication
  static List<FormFieldConfig> getCombinedFields(Set<UserType> selectedRoles) {
    final combinedFields = <FormFieldConfig>[];
    final addedFieldKeys = <String>{};

    // Always add common fields first
    for (final field in commonFields) {
      combinedFields.add(field);
      addedFieldKeys.add(field.key);
    }

    // Add role-specific fields
    for (final role in selectedRoles) {
      final roleFields = _getRoleFields(role);
      for (final field in roleFields) {
        // Skip if field already added (smart deduplication)
        if (!addedFieldKeys.contains(field.key)) {
          combinedFields.add(field);
          addedFieldKeys.add(field.key);
        }
      }
    }

    // Apply conditional logic
    return _applyConditionalLogic(combinedFields, selectedRoles);
  }

  static List<FormFieldConfig> _getRoleFields(UserType role) {
    switch (role) {
      case UserType.driver:
        return driverFields;
      case UserType.fleetOwner:
        return fleetOwnerFields;
      case UserType.broker:
        return brokerFields;
      case UserType.transporter:
        return transporterFields;
    }
  }

  static List<FormFieldConfig> _applyConditionalLogic(
    List<FormFieldConfig> fields,
    Set<UserType> selectedRoles,
  ) {
    final processedFields = <FormFieldConfig>[];

    for (final field in fields) {
      // Handle PAN Number - required for Fleet Owner, Broker, Transporter
      if (field.key == 'panNumber') {
        final needsPan = selectedRoles.any((role) =>
            role == UserType.fleetOwner ||
            role == UserType.broker ||
            role == UserType.transporter);
        if (needsPan) {
          processedFields.add(field.copyWith(isRequired: true));
        } else {
          processedFields.add(field);
        }
        continue;
      }

      // Handle office address - shared between Fleet Owner and Broker
      if (field.key == 'officeAddress') {
        final needsOfficeAddress = selectedRoles.any(
            (role) => role == UserType.fleetOwner || role == UserType.broker);
        if (needsOfficeAddress) {
          processedFields.add(field);
        }
        continue;
      }

      // Handle branch offices - shared between Fleet Owner and Broker
      if (field.key == 'branchOffices') {
        final needsBranchOffices = selectedRoles.any(
            (role) => role == UserType.fleetOwner || role == UserType.broker);
        if (needsBranchOffices) {
          processedFields.add(field);
        }
        continue;
      }

      // Add all other fields
      processedFields.add(field);
    }

    return processedFields;
  }

  /// Get grouped fields for display
  static Map<String, List<FormFieldConfig>> getGroupedFields(
      Set<UserType> selectedRoles) {
    final combinedFields = getCombinedFields(selectedRoles);
    final groups = <String, List<FormFieldConfig>>{};

    // Common section
    groups['✅ Base Section – Common to All Roles'] = combinedFields
        .where((field) => commonFields.any((common) => common.key == field.key))
        .toList();

    // Role-specific sections
    for (final role in selectedRoles) {
      final roleFields = _getRoleFields(role);
      final displayFields = combinedFields
          .where((field) =>
              roleFields.any((roleField) => roleField.key == field.key))
          .toList();

      if (displayFields.isNotEmpty) {
        final icon = _getRoleIcon(role);
        groups['$icon ${role.displayName} Information'] = displayFields;
      }
    }

    return groups;
  }

  static String _getRoleIcon(UserType role) {
    switch (role) {
      case UserType.driver:
        return '🛣️';
      case UserType.fleetOwner:
        return '🚛';
      case UserType.broker:
        return '🤝';
      case UserType.transporter:
        return '📦';
    }
  }
}

/// Configuration for a form field
class FormFieldConfig {
  final String key;
  final String label;
  final FormFieldType type;
  final bool isRequired;
  final String hint;
  final String icon;
  final List<String>? options;
  final int? maxLength;
  final bool isReadOnly;

  const FormFieldConfig({
    required this.key,
    required this.label,
    required this.type,
    required this.isRequired,
    required this.hint,
    required this.icon,
    this.options,
    this.maxLength,
    this.isReadOnly = false,
  });

  FormFieldConfig copyWith({
    String? key,
    String? label,
    FormFieldType? type,
    bool? isRequired,
    String? hint,
    String? icon,
    List<String>? options,
    int? maxLength,
    bool? isReadOnly,
  }) {
    return FormFieldConfig(
      key: key ?? this.key,
      label: label ?? this.label,
      type: type ?? this.type,
      isRequired: isRequired ?? this.isRequired,
      hint: hint ?? this.hint,
      icon: icon ?? this.icon,
      options: options ?? this.options,
      maxLength: maxLength ?? this.maxLength,
      isReadOnly: isReadOnly ?? this.isReadOnly,
    );
  }
}

/// Types of form fields
enum FormFieldType {
  text,
  email,
  phone,
  number,
  dropdown,
  multiSelect,
  compactMultiSelect,
  radio,
  yesNo,
  image,
  address,
}
