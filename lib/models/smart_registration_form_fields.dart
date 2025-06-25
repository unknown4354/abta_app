import 'package:flutter/foundation.dart';
import '../models/user_type.dart';
import '../models/india_cities.dart';
import '../models/route_entry.dart';

/// Form field types
enum FormFieldType {
  text,
  phone,
  email,
  number,
  dropdown,
  multiSelect,
  compactMultiSelect,
  radio,
  yesNo,
  address,
  image,
  date,
  multipleRoutes,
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
  final String? validationPattern;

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
    this.validationPattern,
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
    String? validationPattern,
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
      validationPattern: validationPattern ?? this.validationPattern,
    );
  }
}

/// Smart Registration Form Fields
class SmartRegistrationFormFields {
  SmartRegistrationFormFields._();

  // Base Section – Common to All Roles (Registration Page 1)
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
      key: 'phoneNumber',
      label: 'Mobile Number (Primary)',
      type: FormFieldType.phone,
      isRequired: true,
      hint: 'OTP verified number',
      icon: 'phone',
      isReadOnly: true,
    ),
    FormFieldConfig(
      key: 'alternateNumber',
      label: 'Alternate Number',
      type: FormFieldType.phone,
      isRequired: false,
      hint: 'Optional alternate contact',
      icon: 'phone',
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
      isRequired: false,
      hint: 'Optional profile picture',
      icon: 'photo_camera',
    ),
    FormFieldConfig(
      key: 'languagesSpoken',
      label: 'Languages Spoken',
      type: FormFieldType.compactMultiSelect,
      isRequired: true,
      hint: 'Select languages you speak',
      icon: 'language',
      options: [
        'Hindi',
        'English',
        'Marathi',
        'Gujarati',
        'Punjabi',
        'Bengali',
        'Tamil',
        'Telugu',
        'Kannada',
        'Malayalam',
      ],
    ),
    FormFieldConfig(
      key: 'yearsInTransport',
      label: 'Years in Transport Industry',
      type: FormFieldType.number,
      isRequired: true,
      hint: 'Total years of experience',
      icon: 'timeline',
    ),
    FormFieldConfig(
      key: 'hearAboutUs',
      label: 'How did you hear about us?',
      type: FormFieldType.dropdown,
      isRequired: true,
      hint: 'Select source',
      icon: 'info',
      options: [
        'Google Search',
        'Social Media',
        'Friend/Colleague',
        'Advertisement',
        'Transport Hub',
        'Other',
      ],
    ),
    FormFieldConfig(
      key: 'reference1Name',
      label: 'Industry Reference 1 - Name',
      type: FormFieldType.text,
      isRequired: true,
      hint: 'Name of first reference (mandatory)',
      icon: 'person',
    ),
    FormFieldConfig(
      key: 'reference1Contact',
      label: 'Industry Reference 1 - Contact',
      type: FormFieldType.phone,
      isRequired: true,
      hint: 'Phone number of first reference (mandatory)',
      icon: 'phone',
    ),
    FormFieldConfig(
      key: 'reference2Name',
      label: 'Industry Reference 2 - Name',
      type: FormFieldType.text,
      isRequired: true,
      hint: 'Name of second reference (mandatory)',
      icon: 'person',
    ),
    FormFieldConfig(
      key: 'reference2Contact',
      label: 'Industry Reference 2 - Contact',
      type: FormFieldType.phone,
      isRequired: true,
      hint: 'Phone number of second reference (mandatory)',
      icon: 'phone',
    ),
  ];

  // Driver Specific Fields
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
        'Tanker',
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

  // Fleet Owner Specific Fields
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
      type: FormFieldType.compactMultiSelect,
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
        'Tanker',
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
      key: 'panNumber',
      label: 'PAN Number',
      type: FormFieldType.text,
      isRequired: false,
      hint: 'Optional for Fleet Owners',
      icon: 'credit_card',
      maxLength: 10,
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
      label: 'Branch Offices / Locations',
      type: FormFieldType.compactMultiSelect,
      isRequired: false,
      hint: 'Select cities where you have presence',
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
        'Surat',
      ],
    ),
  ];

  // Broker Specific Fields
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
      label: 'Branch Offices / Operating Cities',
      type: FormFieldType.compactMultiSelect,
      isRequired: false,
      hint: 'Select cities where you operate',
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
        'Surat',
      ],
    ),
    FormFieldConfig(
      key: 'panNumber',
      label: 'PAN Number',
      type: FormFieldType.text,
      isRequired: true,
      hint: 'Required for business operations',
      icon: 'credit_card',
      maxLength: 10,
    ),
    FormFieldConfig(
      key: 'operatingRoutes',
      label: 'Operating Routes',
      type: FormFieldType.multipleRoutes,
      isRequired: true,
      hint: 'Add routes where you operate (from → to)',
      icon: 'route',
    ),
    FormFieldConfig(
      key: 'vehicleTypesHandled',
      label: 'Types of Vehicles You Handle/Book',
      type: FormFieldType.compactMultiSelect,
      isRequired: true,
      hint: 'Select vehicle types you work with',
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
        'Tanker',
      ],
    ),
  ];

  // Transporter Specific Fields
  static const List<FormFieldConfig> transporterFields = [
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
      label: 'Branch Offices / Service Areas',
      type: FormFieldType.compactMultiSelect,
      isRequired: false,
      hint: 'Select cities where you provide services',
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
        'Surat',
      ],
    ),
    FormFieldConfig(
      key: 'panNumber',
      label: 'PAN Number',
      type: FormFieldType.text,
      isRequired: true,
      hint: 'Required for business operations',
      icon: 'credit_card',
      maxLength: 10,
    ),
    FormFieldConfig(
      key: 'operatingRoutes',
      label: 'Operating Routes',
      type: FormFieldType.multipleRoutes,
      isRequired: true,
      hint: 'Add routes where you operate (from → to)',
      icon: 'route',
    ),
    FormFieldConfig(
      key: 'vehicleTypesHandled',
      label: 'Types of Vehicles You Handle',
      type: FormFieldType.compactMultiSelect,
      isRequired: true,
      hint: 'Select vehicle types you work with',
      icon: 'local_shipping',
      options: [
        'Heavy Truck',
        'Medium Truck',
        'Light Truck',
        'Tipper',
        'Container',
        'Trailer',
        'Tanker',
      ],
    ),
  ];

  // Cache for field configurations to prevent rebuilds during input
  static final Map<String, FormFieldConfig> _fieldConfigCache = {};
  static final Map<String, String> _stableFieldKeys = {};
  static final Set<String> _fieldsBeingEdited = {};

  /// Mark field as being actively edited
  static void markFieldAsEditing(String fieldKey) {
    _fieldsBeingEdited.add(fieldKey);
  }

  /// Mark field as no longer being edited
  static void unmarkFieldAsEditing(String fieldKey) {
    _fieldsBeingEdited.remove(fieldKey);
  }

  /// Check if field is currently being edited
  static bool isFieldBeingEdited(String fieldKey) {
    return _fieldsBeingEdited.contains(fieldKey);
  }

  /// Get cached field configuration or create new one
  static FormFieldConfig _getCachedFieldConfig(
    String fieldKey,
    FormFieldConfig Function() configBuilder,
  ) {
    final cacheKey = fieldKey;
    if (_fieldConfigCache.containsKey(cacheKey)) {
      return _fieldConfigCache[cacheKey]!;
    }

    final config = configBuilder();
    _fieldConfigCache[cacheKey] = config;
    return config;
  }

  /// Clear field configuration cache (call when roles change)
  static void clearFieldCache() {
    _fieldConfigCache.clear();
    _stableFieldKeys.clear();
    _fieldsBeingEdited.clear();
  }

  /// Generate stable field key to prevent rebuilds during input
  static String _getStableFieldKey(String baseKey, Set<UserType> roles) {
    final roleKey = roles.map((r) => r.name).toSet().join('_');
    final stableKey = '${baseKey}_$roleKey';
    _stableFieldKeys[baseKey] = stableKey;
    return stableKey;
  }

  /// Get combined fields for selected roles with smart deduplication
  static List<FormFieldConfig> getCombinedFields(Set<UserType> selectedRoles) {
    final combinedFields = <FormFieldConfig>[];
    final addedFieldKeys = <String>{};
    final fieldTracker =
        <String, Set<UserType>>{}; // Track which roles use which fields

    // Always add common fields first
    for (final field in commonFields) {
      combinedFields.add(field);
      addedFieldKeys.add(field.key);
      fieldTracker[field.key] = selectedRoles; // Mark as used by all roles
    }

    // Add role-specific fields with smart deduplication
    for (final role in selectedRoles) {
      final roleFields = _getRoleFields(role);
      for (final field in roleFields) {
        if (!addedFieldKeys.contains(field.key)) {
          combinedFields.add(field);
          addedFieldKeys.add(field.key);
          fieldTracker[field.key] = {role};
        } else {
          // Field already exists, track that this role also uses it
          fieldTracker[field.key]?.add(role);
        }
      }
    }

    // Apply conditional logic with field usage tracking
    return _applyConditionalLogic(combinedFields, selectedRoles, fieldTracker);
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
    Map<String, Set<UserType>> fieldTracker,
  ) {
    final processedFields = <FormFieldConfig>[];
    final processedKeys = <String>{};

    for (final field in fields) {
      // Skip if already processed
      if (processedKeys.contains(field.key)) {
        continue;
      }

      // Add field tracking metadata to help with form rendering
      final fieldUsedByRoles = fieldTracker[field.key] ?? <UserType>{};

      // Handle PAN Number - consolidate all PAN requirements with stable caching
      if (field.key == 'panNumber') {
        final cacheKey = _getStableFieldKey('panNumber', selectedRoles);
        final panField = _getCachedFieldConfig(cacheKey, () {
          final hasDriver = selectedRoles.contains(UserType.driver);
          final hasFleetOwner = selectedRoles.contains(UserType.fleetOwner);
          final hasBrokerOrTransporter = selectedRoles.any(
            (role) => role == UserType.broker || role == UserType.transporter,
          );

          // In development mode, make PAN always optional
          if (kDebugMode) {
            String label = 'PAN Number (DEV: Optional)';
            String hint = 'Development mode: PAN validation bypassed';

            if (hasBrokerOrTransporter || hasFleetOwner) {
              return field.copyWith(
                isRequired: false,
                hint: hint,
                label: label,
              );
            }
          }

          if (hasBrokerOrTransporter) {
            return field.copyWith(
              isRequired: true,
              hint: 'Mandatory for business operations',
              label: 'PAN Number',
            );
          } else if (hasFleetOwner && !hasDriver) {
            return field.copyWith(
              isRequired: false,
              hint: 'Optional for Fleet Owners only',
              label: 'PAN Number (Optional)',
            );
          } else if (hasFleetOwner && hasDriver) {
            return field.copyWith(
              isRequired: false,
              hint: 'Optional for Fleet Owner operations',
              label: 'PAN Number (Optional for Business)',
            );
          }
          return field; // Fallback
        });

        // Only add if needed for the selected roles
        final needsPan = selectedRoles.any(
          (role) =>
              role == UserType.fleetOwner ||
              role == UserType.broker ||
              role == UserType.transporter,
        );

        if (needsPan) {
          processedFields.add(panField);
        }
        processedKeys.add(field.key);
        continue;
      }

      // Handle GST Number - consolidate different GST requirements
      if (field.key == 'gstNumber') {
        final cacheKey = 'gstNumber_${selectedRoles.toString()}';
        final gstField = _getCachedFieldConfig(cacheKey, () {
          final hasFleetOwner = selectedRoles.contains(UserType.fleetOwner);
          final hasBrokerOrTransporter = selectedRoles.any(
            (role) => role == UserType.broker || role == UserType.transporter,
          );

          // In development mode, make GST always optional
          if (kDebugMode) {
            String label = 'GST Number / Enrollment ID (DEV: Optional)';
            String hint = 'Development mode: GST validation bypassed';

            if (hasBrokerOrTransporter || hasFleetOwner) {
              return field.copyWith(
                isRequired: false,
                hint: hint,
                label: label,
              );
            }
          }

          if (hasBrokerOrTransporter) {
            return field.copyWith(
              isRequired: true,
              hint: 'Mandatory GST/Enrollment ID for business operations',
              label: 'GST Number / Enrollment ID',
            );
          } else if (hasFleetOwner) {
            return field.copyWith(
              isRequired: false,
              hint: 'Optional if under GST threshold',
              label: 'GST Number / Transporter ID (Optional)',
            );
          }
          return field; // Fallback to original field
        });

        // Only add if needed for the selected roles
        final hasFleetOwner = selectedRoles.contains(UserType.fleetOwner);
        final hasBrokerOrTransporter = selectedRoles.any(
          (role) => role == UserType.broker || role == UserType.transporter,
        );

        if (hasBrokerOrTransporter || hasFleetOwner) {
          processedFields.add(gstField);
        }

        processedKeys.add(field.key);
        continue;
      }

      // Handle Business Address - consolidate office/head office requirements with stable caching
      if (field.key == 'businessAddress') {
        final cacheKey = _getStableFieldKey('businessAddress', selectedRoles);
        final addressField = _getCachedFieldConfig(cacheKey, () {
          final needsBusinessAddress = selectedRoles.any(
            (role) =>
                role == UserType.fleetOwner ||
                role == UserType.broker ||
                role == UserType.transporter,
          );

          if (needsBusinessAddress) {
            // Create a comprehensive label that covers all role contexts
            String label = 'Business Address';
            String hint = 'Complete business address for all your operations';

            final roleContexts = <String>[];
            if (selectedRoles.contains(UserType.fleetOwner)) {
              roleContexts.add('Head Office');
            }
            if (selectedRoles.contains(UserType.broker)) {
              roleContexts.add('Brokerage Office');
            }
            if (selectedRoles.contains(UserType.transporter)) {
              roleContexts.add('Transport Office');
            }

            if (roleContexts.length > 1) {
              label += ' (${roleContexts.join(' / ')})';
              hint =
                  'This address will be used for all your selected roles: ${roleContexts.join(', ')}';
            } else if (roleContexts.isNotEmpty) {
              label += ' (${roleContexts.first})';
            }

            return field.copyWith(label: label, hint: hint, isRequired: true);
          }
          return field; // Fallback
        });

        final needsBusinessAddress = selectedRoles.any(
          (role) =>
              role == UserType.fleetOwner ||
              role == UserType.broker ||
              role == UserType.transporter,
        );

        if (needsBusinessAddress) {
          processedFields.add(addressField);
        }
        processedKeys.add(field.key);
        continue;
      }

      // Handle Branch Offices - completely consolidated approach
      if (field.key == 'branchOffices') {
        final needsBranchOffices = selectedRoles.any(
          (role) =>
              role == UserType.fleetOwner ||
              role == UserType.broker ||
              role == UserType.transporter,
        );

        if (needsBranchOffices) {
          // Create unified label and hint for all roles
          String label = 'Operating Locations';
          String hint =
              'Select all cities where you have business presence or operations';

          final purposes = <String>[];
          if (selectedRoles.contains(UserType.fleetOwner)) {
            purposes.add('fleet operations');
          }
          if (selectedRoles.contains(UserType.broker)) {
            purposes.add('brokerage services');
          }
          if (selectedRoles.contains(UserType.transporter)) {
            purposes.add('transport services');
          }

          if (purposes.length > 1) {
            hint =
                'Select cities where you operate for: ${purposes.join(', ')}';
          }

          // Use the comprehensive city list from IndiaCities instead of limited options
          processedFields.add(
            field.copyWith(
              key: 'branchOffices',
              label: label,
              hint: hint,
              isRequired: false,
              type: FormFieldType.compactMultiSelect,
              options: _getCityOptions(), // Use helper method for city options
            ),
          );
        }
        processedKeys.add(field.key);
        continue;
      }

      // Handle Vehicle Types - COMPLETELY ELIMINATE DUPLICATION
      if (field.key == 'vehicleTypesOwned' ||
          field.key == 'vehicleTypesHandled') {
        // Only process once, using the most comprehensive approach
        if (!processedKeys.contains('vehicleTypes')) {
          final hasFleetOwner = selectedRoles.contains(UserType.fleetOwner);
          final hasBrokerOrTransporter = selectedRoles.any(
            (role) => role == UserType.broker || role == UserType.transporter,
          );

          if (hasFleetOwner || hasBrokerOrTransporter) {
            String label = 'Vehicle Types';
            String hint =
                'Select all vehicle types relevant to your operations';

            // Create comprehensive context-aware label
            final contexts = <String>[];
            if (hasFleetOwner) {
              contexts.add('you own');
            }
            if (hasBrokerOrTransporter) {
              contexts.add('you handle/book');
            }

            if (contexts.length > 1) {
              label += ' (Own & Handle)';
              hint = 'Select vehicle types you own and/or handle for clients';
            } else if (hasFleetOwner) {
              label += ' Owned';
              hint = 'Select vehicle types in your fleet';
            } else {
              label += ' Handled';
              hint = 'Select vehicle types you work with';
            }

            processedFields.add(
              FormFieldConfig(
                key: 'vehicleTypes', // Single unified key
                label: label,
                type: FormFieldType.compactMultiSelect,
                isRequired: true,
                hint: hint,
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
                  'Tanker',
                ],
              ),
            );
          }
          processedKeys.add('vehicleTypes');
          processedKeys.add('vehicleTypesOwned');
          processedKeys.add('vehicleTypesHandled');
        }
        continue;
      }

      // Handle Operating Routes - only for Broker/Transporter
      if (field.key == 'operatingRoutes') {
        final needsOperatingRoutes = selectedRoles.any(
          (role) => role == UserType.broker || role == UserType.transporter,
        );
        if (needsOperatingRoutes) {
          processedFields.add(field);
        }
        processedKeys.add(field.key);
        continue;
      }

      // Default: add field as-is if not already processed
      if (!processedKeys.contains(field.key)) {
        processedFields.add(field);
        processedKeys.add(field.key);
      }
    }

    return processedFields;
  }

  /// Helper method to get comprehensive city options for branch offices
  static List<String> _getCityOptions() {
    // Return a subset of major cities for branch offices to keep UI manageable
    // Users can still add custom locations via address fields if needed
    return [
      'Mumbai',
      'Delhi',
      'Bengaluru',
      'Chennai',
      'Kolkata',
      'Pune',
      'Ahmedabad',
      'Hyderabad',
      'Jaipur',
      'Surat',
      'Kanpur',
      'Lucknow',
      'Nagpur',
      'Indore',
      'Thane',
      'Bhopal',
      'Visakhapatnam',
      'Vadodara',
      'Ghaziabad',
      'Ludhiana',
      'Rajkot',
      'Kochi',
      'Madurai',
      'Varanasi',
      'Coimbatore',
    ];
  }

  /// Get grouped fields for display
  static Map<String, List<FormFieldConfig>> getGroupedFields(
    Set<UserType> selectedRoles,
  ) {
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
          .where(
            (field) =>
                roleFields.any((roleField) => roleField.key == field.key),
          )
          .toList();

      if (displayFields.isNotEmpty) {
        final icon = _getRoleIcon(role);
        groups['$icon ${role.displayName} Information'] = displayFields;
      }
    }

    return groups;
  }

  /// Get fields that have been consolidated across multiple roles
  static List<FormFieldConfig> _getConsolidatedFields(
    List<FormFieldConfig> combinedFields,
    Set<UserType> selectedRoles,
  ) {
    final consolidatedKeys = {
      'panNumber',
      'gstNumber',
      'businessAddress',
      'branchOffices',
    };
    return combinedFields
        .where((field) => consolidatedKeys.contains(field.key))
        .toList();
  }

  /// Get human-readable information about field consolidation
  static Map<String, String> getFieldConsolidationInfo(
    Set<UserType> selectedRoles,
  ) {
    final info = <String, String>{};

    if (selectedRoles.length <= 1) return info;

    final roleNames = selectedRoles.map((r) => r.displayName).join(', ');

    // PAN Number consolidation
    if (selectedRoles.any(
      (r) => r == UserType.broker || r == UserType.transporter,
    )) {
      info['panNumber'] =
          'PAN Number is mandatory for business operations as you selected Broker/Transporter role(s).';
    } else if (selectedRoles.contains(UserType.fleetOwner)) {
      info['panNumber'] = 'PAN Number is optional for Fleet Owner operations.';
    }

    // GST Number consolidation
    if (selectedRoles.any(
      (r) => r == UserType.broker || r == UserType.transporter,
    )) {
      info['gstNumber'] =
          'GST Number/Enrollment ID is mandatory for business operations as you selected Broker/Transporter role(s).';
    } else if (selectedRoles.contains(UserType.fleetOwner)) {
      info['gstNumber'] =
          'GST Number is optional for Fleet Owners if under threshold.';
    }

    // Business Address consolidation
    info['businessAddress'] =
        'Single business address will be used for all your selected roles: $roleNames.';

    // Branch Offices consolidation
    info['branchOffices'] =
        'Branch offices/locations will apply to all your business roles: $roleNames.';

    return info;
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

  /// Generate unique field key for specific form context
  static String generateUniqueFieldKey(String baseKey, String formContext) {
    return '${formContext}_$baseKey';
  }

  /// Check if a field key already exists to prevent duplication
  static bool fieldKeyExists(List<FormFieldConfig> fields, String key) {
    return fields.any((field) => field.key == key);
  }

  /// Get fields with context-specific keys to prevent conflicts
  static List<FormFieldConfig> getFieldsWithUniqueKeys(
    Set<UserType> selectedRoles,
    String formContext,
  ) {
    final baseFields = getCombinedFields(selectedRoles);
    return baseFields.map((field) {
      // For common fields, use original key
      if (commonFields.any((common) => common.key == field.key)) {
        return field;
      }

      // For role-specific fields, add context prefix
      return field.copyWith(
        key: generateUniqueFieldKey(field.key, formContext),
      );
    }).toList();
  }

  /// Extract original field key from unique key
  static String extractOriginalKey(String uniqueKey) {
    final parts = uniqueKey.split('_');
    if (parts.length > 1) {
      return parts.sublist(1).join('_');
    }
    return uniqueKey;
  }
}
