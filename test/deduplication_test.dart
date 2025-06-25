import 'package:flutter_test/flutter_test.dart';
import '../lib/models/smart_registration_form_fields.dart';
import '../lib/models/user_type.dart';
import '../lib/services/form_data_migration_service.dart';

void main() {
  group('Smart Form Deduplication Tests', () {
    test('Single role should have no duplicates', () {
      final fleetOwnerFields =
          SmartRegistrationFormFields.getCombinedFields({UserType.fleetOwner});
      final fieldKeys = fleetOwnerFields.map((f) => f.key).toList();
      final uniqueKeys = fieldKeys.toSet();

      expect(fieldKeys.length, equals(uniqueKeys.length),
          reason: 'Single role should have no duplicate field keys');
    });

    test('Multiple roles should eliminate duplicate fields', () {
      // Test Fleet Owner + Broker combination
      final combinedFields = SmartRegistrationFormFields.getCombinedFields(
          {UserType.fleetOwner, UserType.broker});

      final fieldKeys = combinedFields.map((f) => f.key).toList();
      final uniqueKeys = fieldKeys.toSet();

      expect(fieldKeys.length, equals(uniqueKeys.length),
          reason: 'Combined roles should have no duplicate field keys');

      // Should have consolidated fields
      expect(fieldKeys.contains('panNumber'), true);
      expect(fieldKeys.contains('gstNumber'), true);
      expect(fieldKeys.contains('businessAddress'), true);
      expect(fieldKeys.contains('branchOffices'), true);

      // Should NOT have duplicate vehicle type fields
      expect(fieldKeys.contains('vehicleTypesOwned'), false);
      expect(fieldKeys.contains('vehicleTypesHandled'), false);
      expect(fieldKeys.contains('vehicleTypes'), true,
          reason: 'Should have unified vehicleTypes field');
    });

    test('Vehicle types consolidation works correctly', () {
      final fleetOwnerBrokerFields =
          SmartRegistrationFormFields.getCombinedFields(
              {UserType.fleetOwner, UserType.broker});

      final vehicleTypesField =
          fleetOwnerBrokerFields.firstWhere((f) => f.key == 'vehicleTypes');

      expect(vehicleTypesField.label, contains('Own & Handle'));
      expect(vehicleTypesField.hint, contains('own and/or handle'));
      expect(vehicleTypesField.isRequired, true);
    });

    test('Business address consolidation includes all role contexts', () {
      final multiRoleFields = SmartRegistrationFormFields.getCombinedFields(
          {UserType.fleetOwner, UserType.broker, UserType.transporter});

      final businessAddressField =
          multiRoleFields.firstWhere((f) => f.key == 'businessAddress');

      expect(businessAddressField.label, contains('Head Office'));
      expect(businessAddressField.label, contains('Brokerage Office'));
      expect(businessAddressField.label, contains('Transport Office'));
      expect(businessAddressField.hint, contains('all your selected roles'));
    });

    test('Branch offices consolidation works for all business roles', () {
      final businessRoles = {
        UserType.fleetOwner,
        UserType.broker,
        UserType.transporter
      };
      final fields =
          SmartRegistrationFormFields.getCombinedFields(businessRoles);

      final branchOfficesField =
          fields.firstWhere((f) => f.key == 'branchOffices');

      expect(branchOfficesField.label, equals('Operating Locations'));
      expect(branchOfficesField.hint, contains('fleet operations'));
      expect(branchOfficesField.hint, contains('brokerage services'));
      expect(branchOfficesField.hint, contains('transport services'));
    });

    test('Driver role is not affected by business field consolidation', () {
      final driverFields =
          SmartRegistrationFormFields.getCombinedFields({UserType.driver});
      final fieldKeys = driverFields.map((f) => f.key).toList();

      // Driver should not have business-specific fields
      expect(fieldKeys.contains('gstNumber'), false);
      expect(fieldKeys.contains('panNumber'), false);
      expect(fieldKeys.contains('businessAddress'), false);
      expect(fieldKeys.contains('branchOffices'), false);
      expect(fieldKeys.contains('operatingRoutes'), false);
    });

    test('PAN number requirements are correctly consolidated', () {
      // For broker/transporter - should be mandatory
      final businessFields = SmartRegistrationFormFields.getCombinedFields(
          {UserType.broker, UserType.transporter});
      final businessPanField =
          businessFields.firstWhere((f) => f.key == 'panNumber');

      expect(businessPanField.isRequired, true);
      expect(
          businessPanField.hint, contains('Mandatory for Broker/Transporter'));

      // For fleet owner only - should be optional
      final fleetFields =
          SmartRegistrationFormFields.getCombinedFields({UserType.fleetOwner});
      final fleetPanField = fleetFields.firstWhere((f) => f.key == 'panNumber');

      expect(fleetPanField.isRequired, false);
      expect(fleetPanField.hint, contains('Optional for Fleet Owners'));
    });

    test('Operating routes only appears for broker/transporter', () {
      // Should appear for broker
      final brokerFields =
          SmartRegistrationFormFields.getCombinedFields({UserType.broker});
      expect(brokerFields.any((f) => f.key == 'operatingRoutes'), true);

      // Should appear for transporter
      final transporterFields =
          SmartRegistrationFormFields.getCombinedFields({UserType.transporter});
      expect(transporterFields.any((f) => f.key == 'operatingRoutes'), true);

      // Should NOT appear for fleet owner only
      final fleetFields =
          SmartRegistrationFormFields.getCombinedFields({UserType.fleetOwner});
      expect(fleetFields.any((f) => f.key == 'operatingRoutes'), false);

      // Should NOT appear for driver
      final driverFields =
          SmartRegistrationFormFields.getCombinedFields({UserType.driver});
      expect(driverFields.any((f) => f.key == 'operatingRoutes'), false);
    });

    test('Field count reduction is significant for multiple roles', () {
      // Calculate fields without deduplication
      final allFieldsCount = SmartRegistrationFormFields.commonFields.length +
          SmartRegistrationFormFields.fleetOwnerFields.length +
          SmartRegistrationFormFields.brokerFields.length;

      // Calculate fields with deduplication
      final deduplicatedFields = SmartRegistrationFormFields.getCombinedFields(
          {UserType.fleetOwner, UserType.broker});

      expect(deduplicatedFields.length, lessThan(allFieldsCount),
          reason: 'Deduplication should reduce total field count');

      // Should save at least 4 fields (PAN, GST, Business Address, Branch Offices)
      expect(
          allFieldsCount - deduplicatedFields.length, greaterThanOrEqualTo(4));
    });
  });

  group('Form Data Migration Tests', () {
    test('Vehicle types migration combines owned and handled', () {
      final oldData = {
        'vehicleTypesOwned': ['Heavy Truck', 'Medium Truck'],
        'vehicleTypesHandled': [
          'Light Truck',
          'Tipper',
          'Heavy Truck'
        ], // Has overlap
        'otherField': 'value'
      };

      final migratedData = FormDataMigrationService.migrateFormData(oldData);

      expect(migratedData['vehicleTypes'], isNotNull);
      expect(migratedData['vehicleTypes'], isA<List<String>>());

      final vehicleTypes = migratedData['vehicleTypes'] as List<String>;
      expect(vehicleTypes.contains('Heavy Truck'), true);
      expect(vehicleTypes.contains('Medium Truck'), true);
      expect(vehicleTypes.contains('Light Truck'), true);
      expect(vehicleTypes.contains('Tipper'), true);

      // Should remove duplicates
      expect(vehicleTypes.where((v) => v == 'Heavy Truck').length, equals(1));

      // Old fields should be removed
      expect(migratedData.containsKey('vehicleTypesOwned'), false);
      expect(migratedData.containsKey('vehicleTypesHandled'), false);

      // Other fields should remain
      expect(migratedData['otherField'], equals('value'));
    });

    test('Branch offices migration consolidates location fields', () {
      final oldData = {
        'branchOffices': ['Mumbai', 'Delhi'],
        'operatingCities': ['Chennai', 'Delhi'], // Has overlap
        'serviceAreas': ['Bangalore'],
        'otherField': 'value'
      };

      final migratedData = FormDataMigrationService.migrateFormData(oldData);

      expect(migratedData['branchOffices'], isNotNull);
      final locations = migratedData['branchOffices'] as List<String>;

      expect(locations.contains('Mumbai'), true);
      expect(locations.contains('Delhi'), true);
      expect(locations.contains('Chennai'), true);
      expect(locations.contains('Bangalore'), true);

      // Should remove duplicates
      expect(locations.where((l) => l == 'Delhi').length, equals(1));

      // Old fields should be removed
      expect(migratedData.containsKey('operatingCities'), false);
      expect(migratedData.containsKey('serviceAreas'), false);
    });

    test('Migration detection works correctly', () {
      final oldData = {
        'vehicleTypesOwned': ['Truck'],
        'name': 'Test'
      };
      final newData = {
        'vehicleTypes': ['Truck'],
        'name': 'Test'
      };

      expect(FormDataMigrationService.needsMigration(oldData), true);
      expect(FormDataMigrationService.needsMigration(newData), false);
    });

    test('Migration summary provides useful information', () {
      final oldData = {
        'vehicleTypesOwned': ['Heavy Truck'],
        'vehicleTypesHandled': ['Light Truck'],
        'operatingCities': ['Mumbai'],
      };

      final summary = FormDataMigrationService.getMigrationSummary(oldData);

      expect(summary['vehicleTypes'], isNotNull);
      expect(summary['vehicleTypes']['oldFields'],
          contains('Vehicle Types Owned'));
      expect(summary['vehicleTypes']['oldFields'],
          contains('Vehicle Types Handled'));

      expect(summary['branchOffices'], isNotNull);
      expect(summary['branchOffices']['description'], contains('Consolidated'));
    });

    test('Reference fields are mandatory for all user types', () {
      // Test with different user types to ensure references are always mandatory
      final testUserTypes = [
        {UserType.driver},
        {UserType.fleetOwner},
        {UserType.broker},
        {UserType.transporter},
        {UserType.driver, UserType.fleetOwner},
        {UserType.broker, UserType.transporter},
      ];

      for (final userTypes in testUserTypes) {
        final fields = SmartRegistrationFormFields.getCombinedFields(userTypes);

        // Find reference fields
        final reference1Name =
            fields.firstWhere((f) => f.key == 'reference1Name');
        final reference1Contact =
            fields.firstWhere((f) => f.key == 'reference1Contact');
        final reference2Name =
            fields.firstWhere((f) => f.key == 'reference2Name');
        final reference2Contact =
            fields.firstWhere((f) => f.key == 'reference2Contact');

        // All reference fields should be mandatory
        expect(reference1Name.isRequired, true,
            reason:
                'Reference 1 Name should be mandatory for ${userTypes.join(", ")}');
        expect(reference1Contact.isRequired, true,
            reason:
                'Reference 1 Contact should be mandatory for ${userTypes.join(", ")}');
        expect(reference2Name.isRequired, true,
            reason:
                'Reference 2 Name should be mandatory for ${userTypes.join(", ")}');
        expect(reference2Contact.isRequired, true,
            reason:
                'Reference 2 Contact should be mandatory for ${userTypes.join(", ")}');

        // Check hint text indicates mandatory
        expect(reference1Name.hint, contains('mandatory'),
            reason: 'Reference 1 Name hint should indicate mandatory');
        expect(reference1Contact.hint, contains('mandatory'),
            reason: 'Reference 1 Contact hint should indicate mandatory');
        expect(reference2Name.hint, contains('mandatory'),
            reason: 'Reference 2 Name hint should indicate mandatory');
        expect(reference2Contact.hint, contains('mandatory'),
            reason: 'Reference 2 Contact hint should indicate mandatory');
      }
    });
  });
}
