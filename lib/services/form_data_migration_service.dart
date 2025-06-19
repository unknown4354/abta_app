/// Service for migrating form data from old duplicate fields to new unified fields
class FormDataMigrationService {
  FormDataMigrationService._();

  /// Migrate form data from old field structure to new unified structure
  static Map<String, dynamic> migrateFormData(Map<String, dynamic> oldData) {
    final migratedData = Map<String, dynamic>.from(oldData);

    // Migrate vehicle types fields
    _migrateVehicleTypes(migratedData);

    // Migrate branch offices/locations
    _migrateBranchOffices(migratedData);

    // Clean up old keys that are no longer needed
    _cleanupOldKeys(migratedData);

    return migratedData;
  }

  /// Migrate vehicle types from separate owned/handled fields to unified field
  static void _migrateVehicleTypes(Map<String, dynamic> data) {
    final vehicleTypesOwned = data['vehicleTypesOwned'] as List<dynamic>?;
    final vehicleTypesHandled = data['vehicleTypesHandled'] as List<dynamic>?;

    if (vehicleTypesOwned != null || vehicleTypesHandled != null) {
      final combinedVehicleTypes = <String>{};

      // Add owned vehicle types
      if (vehicleTypesOwned != null) {
        combinedVehicleTypes.addAll(vehicleTypesOwned.cast<String>());
      }

      // Add handled vehicle types
      if (vehicleTypesHandled != null) {
        combinedVehicleTypes.addAll(vehicleTypesHandled.cast<String>());
      }

      // Store in unified field
      if (combinedVehicleTypes.isNotEmpty) {
        data['vehicleTypes'] = combinedVehicleTypes.toList();
      }
    }
  }

  /// Migrate branch offices from multiple role-specific fields to unified field
  static void _migrateBranchOffices(Map<String, dynamic> data) {
    // Branch offices might exist with different keys from different roles
    final branchOfficesKeys = [
      'branchOffices',
      'operatingLocations',
      'operatingCities',
      'serviceAreas',
    ];

    final combinedLocations = <String>{};

    for (final key in branchOfficesKeys) {
      final locations = data[key] as List<dynamic>?;
      if (locations != null) {
        combinedLocations.addAll(locations.cast<String>());
      }
    }

    if (combinedLocations.isNotEmpty) {
      data['branchOffices'] = combinedLocations.toList();
    }
  }

  /// Clean up old field keys that are no longer needed
  static void _cleanupOldKeys(Map<String, dynamic> data) {
    final keysToRemove = [
      'vehicleTypesOwned',
      'vehicleTypesHandled',
      'operatingLocations',
      'operatingCities',
      'serviceAreas',
    ];

    for (final key in keysToRemove) {
      data.remove(key);
    }
  }

  /// Get field mapping for displaying migrated data
  static Map<String, String> getFieldMigrationMapping() {
    return {
      'vehicleTypesOwned': 'vehicleTypes',
      'vehicleTypesHandled': 'vehicleTypes',
      'operatingLocations': 'branchOffices',
      'operatingCities': 'branchOffices',
      'serviceAreas': 'branchOffices',
    };
  }

  /// Check if data needs migration
  static bool needsMigration(Map<String, dynamic> data) {
    final oldKeys = [
      'vehicleTypesOwned',
      'vehicleTypesHandled',
      'operatingLocations',
      'operatingCities',
      'serviceAreas',
    ];

    return oldKeys.any((key) => data.containsKey(key));
  }

  /// Get migration summary for user display
  static Map<String, dynamic> getMigrationSummary(
      Map<String, dynamic> oldData) {
    final summary = <String, dynamic>{};

    // Vehicle types migration
    final vehicleTypesOwned = oldData['vehicleTypesOwned'] as List<dynamic>?;
    final vehicleTypesHandled =
        oldData['vehicleTypesHandled'] as List<dynamic>?;

    if (vehicleTypesOwned != null || vehicleTypesHandled != null) {
      summary['vehicleTypes'] = {
        'oldFields': [
          if (vehicleTypesOwned != null) 'Vehicle Types Owned',
          if (vehicleTypesHandled != null) 'Vehicle Types Handled',
        ],
        'newField': 'Vehicle Types (Own & Handle)',
        'description':
            'Combined your owned and handled vehicle types into a single field',
      };
    }

    // Branch offices migration
    final hasOldBranchFields = [
      'operatingLocations',
      'operatingCities',
      'serviceAreas',
    ].any((key) => oldData.containsKey(key));

    if (hasOldBranchFields) {
      summary['branchOffices'] = {
        'oldFields': [
          'Operating Locations',
          'Service Areas',
          'Operating Cities'
        ],
        'newField': 'Operating Locations',
        'description':
            'Consolidated all location-based fields into unified operating locations',
      };
    }

    return summary;
  }
}
