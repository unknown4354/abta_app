import 'dart:io';
import 'dart:math';

void main() async {
  print('🚀 ABTA Registration Test Data Generator');
  print('========================================');

  final generator = RegistrationTestDataGenerator();

  // Generate test data for all user types
  await generator.generateAllTestData();

  print('\n✅ Test data generation completed!');
  print('📁 Check the generated JSON files in the output directory');
}

class RegistrationTestDataGenerator {
  final Random _random = Random();

  // Indian Names
  final List<String> _firstNames = [
    'Rajesh',
    'Suresh',
    'Mohammed',
    'Amit',
    'Ravi',
    'Sanjay',
    'Anil',
    'Manoj',
    'Vinod',
    'Ashok',
    'Ramesh',
    'Mahesh',
    'Dinesh',
    'Prakash',
    'Deepak',
    'Sandeep',
    'Ajay',
    'Vijay',
    'Santosh',
    'Pradeep',
    'Arjun',
    'Kiran',
    'Nitin',
    'Sachin',
    'Rohit',
    'Gaurav',
    'Manish',
    'Rakesh',
    'Yogesh',
    'Naveen',
    'Pawan',
    'Anuj',
    'Vivek',
    'Shyam',
    'Ankit',
    'Akash',
    'Aman',
    'Anand',
    'Arun',
    'Ashish'
  ];

  final List<String> _lastNames = [
    'Kumar',
    'Patel',
    'Singh',
    'Ali',
    'Sharma',
    'Gupta',
    'Verma',
    'Yadav',
    'Reddy',
    'Nair',
    'Iyer',
    'Shah',
    'Mehta',
    'Jain',
    'Agarwal',
    'Bansal',
    'Mittal',
    'Malhotra',
    'Chopra',
    'Kapoor',
    'Srivastava',
    'Tiwari',
    'Pandey',
    'Mishra',
    'Chaudhary',
    'Joshi',
    'Saxena',
    'Arora',
    'Bhatia',
    'Sethi'
  ];

  // Indian Cities
  final List<String> _cities = [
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
    'Lucknow',
    'Kanpur',
    'Nagpur',
    'Indore',
    'Thane',
    'Bhopal',
    'Visakhapatnam',
    'Patna',
    'Vadodara',
    'Ghaziabad'
  ];

  final List<String> _states = [
    'Maharashtra',
    'Gujarat',
    'Rajasthan',
    'Punjab',
    'Haryana',
    'Uttar Pradesh',
    'Madhya Pradesh',
    'Karnataka',
    'Tamil Nadu',
    'Andhra Pradesh',
    'Telangana',
    'West Bengal',
    'Bihar',
    'Odisha',
    'Assam',
    'Kerala'
  ];

  // Vehicle Types
  final List<String> _vehicleTypes = [
    'Heavy Truck',
    'Medium Truck',
    'Light Truck',
    'Tipper',
    'Container',
    'Trailer',
    'Tanker'
  ];

  // Languages
  final List<String> _languages = [
    'Hindi',
    'English',
    'Marathi',
    'Gujarati',
    'Punjabi',
    'Bengali',
    'Tamil',
    'Telugu',
    'Kannada',
    'Malayalam'
  ];

  // Company prefixes and suffixes
  final List<String> _companyPrefixes = [
    'Trans',
    'Express',
    'Rapid',
    'Swift',
    'Global',
    'Metro',
    'Highway',
    'Speed',
    'Safe',
    'Reliable',
    'Premium',
    'Elite',
    'Super',
    'Ultra',
    'Mega',
    'Star'
  ];

  final List<String> _companySuffixes = [
    'Logistics',
    'Transport',
    'Cargo',
    'Express',
    'Solutions',
    'Services',
    'Freight',
    'Movers',
    'Carriers',
    'Fleet',
    'Motors',
    'Trucking'
  ];

  Future<void> generateAllTestData() async {
    // Create output directory
    final directory = Directory('registration_test_data');
    if (!await directory.exists()) {
      await directory.create();
    }

    // Generate data for each user type
    await _generateDriversData(directory, 50);
    await _generateFleetOwnersData(directory, 30);
    await _generateBrokersData(directory, 25);
    await _generateTransportersData(directory, 20);
    await _generateMultiRoleUsersData(directory, 15);

    // Generate summary
    await _generateSummary(directory);
  }

  Future<void> _generateDriversData(Directory directory, int count) async {
    print('📋 Generating $count Driver registrations...');

    final drivers = <Map<String, dynamic>>[];

    for (int i = 0; i < count; i++) {
      final driver = _generateBaseUserData('driver_${i + 1}');

      // Add driver-specific fields
      driver.addAll({
        'userRoles': ['UserType.driver'],
        'selectedRoles': ['driver'],

        // Driver specific data
        'homeAddress': _generateAddress(),
        'aadhaarNumber': _generateAadhaarNumber(),
        'panNumber': _random.nextBool() ? _generatePanNumber() : null,
        'drivingLicenseNumber': _generateLicenseNumber(),
        'drivingLicensePhoto': 'license_photo_${i + 1}.jpg',
        'truckTypePreference': _getRandomSubset(_vehicleTypes, 2, 4),
        'drivingExperience': _random.nextInt(20) + 1,
        'policeVerification': _random.nextBool() ? 'Yes' : 'No',

        // Registration metadata
        'registrationStep': 'completed',
        'registrationCompletedAt': DateTime.now()
            .subtract(Duration(days: _random.nextInt(30)))
            .toIso8601String(),
        'documentsSubmitted': true,
        'verificationStatus': _getRandomVerificationStatus(),
      });

      drivers.add(driver);
    }

    await _writeToFile(directory, 'drivers_registration_data.json', drivers);
    print('✅ Generated ${drivers.length} driver registrations');
  }

  Future<void> _generateFleetOwnersData(Directory directory, int count) async {
    print('📋 Generating $count Fleet Owner registrations...');

    final fleetOwners = <Map<String, dynamic>>[];

    for (int i = 0; i < count; i++) {
      final fleetOwner = _generateBaseUserData('fleet_owner_${i + 1}');

      // Add fleet owner specific fields
      fleetOwner.addAll({
        'userRoles': ['UserType.fleetOwner'],
        'selectedRoles': ['fleetOwner'],

        // Fleet Owner specific data
        'numberOfTrucks': _random.nextInt(50) + 5,
        'vehicleTypesOwned': _getRandomSubset(_vehicleTypes, 2, 5),
        'gstNumber': _random.nextBool() ? _generateGstNumber() : null,
        'panNumber': _generatePanNumber(),
        'businessAddress': _generateAddress(),
        'branchOffices': _getRandomSubset(_cities, 1, 4),

        // Business details
        'companyName': _generateCompanyName(),
        'businessRegistrationNumber': _generateBusinessRegNumber(),
        'fleetCapacity': _random.nextInt(1000) + 100,

        // Registration metadata
        'registrationStep': 'completed',
        'registrationCompletedAt': DateTime.now()
            .subtract(Duration(days: _random.nextInt(30)))
            .toIso8601String(),
        'documentsSubmitted': true,
        'verificationStatus': _getRandomVerificationStatus(),
      });

      fleetOwners.add(fleetOwner);
    }

    await _writeToFile(
        directory, 'fleet_owners_registration_data.json', fleetOwners);
    print('✅ Generated ${fleetOwners.length} fleet owner registrations');
  }

  Future<void> _generateBrokersData(Directory directory, int count) async {
    print('📋 Generating $count Broker registrations...');

    final brokers = <Map<String, dynamic>>[];

    for (int i = 0; i < count; i++) {
      final broker = _generateBaseUserData('broker_${i + 1}');

      // Add broker specific fields
      broker.addAll({
        'userRoles': ['UserType.broker'],
        'selectedRoles': ['broker'],

        // Broker specific data
        'gstNumber': _generateGstNumber(),
        'businessAddress': _generateAddress(),
        'branchOffices': _getRandomSubset(_cities, 1, 3),
        'panNumber': _generatePanNumber(),
        'operatingRoutes': _generateOperatingRoutes(),
        'vehicleTypesHandled': _getRandomSubset(_vehicleTypes, 3, 6),

        // Business details
        'brokerLicenseNumber': _generateBrokerLicenseNumber(),
        'operatingAreas': _getRandomSubset(_states, 2, 5),
        'specialization': _getRandomSubset([
          'Heavy Machinery',
          'Perishables',
          'Chemical Transport',
          'Electronics',
          'Construction Materials',
          'Consumer Goods',
          'Automotive Parts'
        ], 1, 3),

        // Registration metadata
        'registrationStep': 'completed',
        'registrationCompletedAt': DateTime.now()
            .subtract(Duration(days: _random.nextInt(30)))
            .toIso8601String(),
        'documentsSubmitted': true,
        'verificationStatus': _getRandomVerificationStatus(),
      });

      brokers.add(broker);
    }

    await _writeToFile(directory, 'brokers_registration_data.json', brokers);
    print('✅ Generated ${brokers.length} broker registrations');
  }

  Future<void> _generateTransportersData(Directory directory, int count) async {
    print('📋 Generating $count Transporter registrations...');

    final transporters = <Map<String, dynamic>>[];

    for (int i = 0; i < count; i++) {
      final transporter = _generateBaseUserData('transporter_${i + 1}');

      // Add transporter specific fields
      transporter.addAll({
        'userRoles': ['UserType.transporter'],
        'selectedRoles': ['transporter'],

        // Transporter specific data
        'gstNumber': _generateGstNumber(),
        'businessAddress': _generateAddress(),
        'branchOffices': _getRandomSubset(_cities, 1, 4),
        'panNumber': _generatePanNumber(),
        'operatingRoutes': _generateOperatingRoutes(),
        'ownsTrucks': _random.nextBool() ? 'Yes' : 'No',
        'operatingStates': _getRandomSubset(_states, 2, 6),
        'cargoTypes': _getRandomSubset([
          'FMCG',
          'Chemicals',
          'Hazardous',
          'General Cargo',
          'Perishables',
          'Electronics'
        ], 1, 4),
        'maxLoadCapacity': _random.nextInt(50) + 10,

        // Business details
        'companyName': _generateCompanyName(),
        'transportLicenseNumber': _generateTransportLicenseNumber(),
        'serviceAreas': _getRandomSubset(_states, 2, 4).join(', '),
        'serviceTypes': _getRandomSubset([
          'Door-to-Door',
          'Warehouse to Warehouse',
          'Express Delivery',
          'Part Load',
          'Full Load',
          'Multi-city'
        ], 1, 3),

        // Registration metadata
        'registrationStep': 'completed',
        'registrationCompletedAt': DateTime.now()
            .subtract(Duration(days: _random.nextInt(30)))
            .toIso8601String(),
        'documentsSubmitted': true,
        'verificationStatus': _getRandomVerificationStatus(),
      });

      transporters.add(transporter);
    }

    await _writeToFile(
        directory, 'transporters_registration_data.json', transporters);
    print('✅ Generated ${transporters.length} transporter registrations');
  }

  Future<void> _generateMultiRoleUsersData(
      Directory directory, int count) async {
    print('📋 Generating $count Multi-Role registrations...');

    final multiRoleUsers = <Map<String, dynamic>>[];

    final roleCombinations = [
      ['fleetOwner', 'broker'],
      ['fleetOwner', 'transporter'],
      ['broker', 'transporter'],
      ['fleetOwner', 'broker', 'transporter'],
    ];

    for (int i = 0; i < count; i++) {
      final multiUser = _generateBaseUserData('multi_role_${i + 1}');
      final selectedRoles =
          roleCombinations[_random.nextInt(roleCombinations.length)];

      // Add multi-role specific fields
      multiUser.addAll({
        'userRoles': selectedRoles.map((role) => 'UserType.$role').toList(),
        'selectedRoles': selectedRoles,

        // Combined fields based on roles
        'gstNumber': _generateGstNumber(),
        'businessAddress': _generateAddress(),
        'branchOffices': _getRandomSubset(_cities, 1, 4),
        'panNumber': _generatePanNumber(),
        'companyName': _generateCompanyName(),

        // Role-specific fields
        if (selectedRoles.contains('fleetOwner')) ...{
          'numberOfTrucks': _random.nextInt(30) + 5,
          'vehicleTypesOwned': _getRandomSubset(_vehicleTypes, 2, 4),
        },
        if (selectedRoles.contains('broker')) ...{
          'brokerLicenseNumber': _generateBrokerLicenseNumber(),
          'vehicleTypesHandled': _getRandomSubset(_vehicleTypes, 3, 5),
        },
        if (selectedRoles.contains('transporter')) ...{
          'transportLicenseNumber': _generateTransportLicenseNumber(),
          'operatingStates': _getRandomSubset(_states, 2, 5),
          'cargoTypes': _getRandomSubset(
              ['FMCG', 'General Cargo', 'Electronics', 'Chemicals'], 1, 3),
          'maxLoadCapacity': _random.nextInt(40) + 15,
        },
        'operatingRoutes': _generateOperatingRoutes(),

        // Registration metadata
        'registrationStep': 'completed',
        'registrationCompletedAt': DateTime.now()
            .subtract(Duration(days: _random.nextInt(30)))
            .toIso8601String(),
        'documentsSubmitted': true,
        'verificationStatus': _getRandomVerificationStatus(),
      });

      multiRoleUsers.add(multiUser);
    }

    await _writeToFile(
        directory, 'multi_role_registration_data.json', multiRoleUsers);
    print('✅ Generated ${multiRoleUsers.length} multi-role registrations');
  }

  Map<String, dynamic> _generateBaseUserData(String userId) {
    final firstName = _firstNames[_random.nextInt(_firstNames.length)];
    final lastName = _lastNames[_random.nextInt(_lastNames.length)];
    final fullName = '$firstName $lastName';

    return {
      'id': userId,
      'fullName': fullName,
      'phoneNumber': _generatePhoneNumber(),
      'alternateNumber': _random.nextBool() ? _generatePhoneNumber() : null,
      'email': _generateEmail(firstName, lastName),
      'profilePhoto': _random.nextBool() ? 'profile_$userId.jpg' : null,
      'languagesSpoken': _getRandomSubset(_languages, 2, 4),
      'yearsInTransport': _random.nextInt(25) + 1,
      'hearAboutUs': _getRandomSource(),
      'reference1Name': _generateReferenceName(),
      'reference1Contact': _generatePhoneNumber(),
      'reference2Name': _generateReferenceName(),
      'reference2Contact': _generatePhoneNumber(),

      // Registration status
      'isActive': true,
      'phoneVerified': true,
      'emailVerified': _random.nextBool(),
      'createdAt': DateTime.now()
          .subtract(Duration(days: _random.nextInt(60)))
          .toIso8601String(),
      'lastLogin': DateTime.now()
          .subtract(Duration(hours: _random.nextInt(72)))
          .toIso8601String(),
      'rating': (_random.nextDouble() * 2 + 3).toStringAsFixed(1), // 3.0 to 5.0
      'totalTrips': _random.nextInt(100),
      'location':
          '${_cities[_random.nextInt(_cities.length)]}, ${_states[_random.nextInt(_states.length)]}',
    };
  }

  String _generatePhoneNumber() {
    final prefixes = [
      '91',
      '98',
      '97',
      '96',
      '95',
      '94',
      '93',
      '92',
      '90',
      '89'
    ];
    final prefix = prefixes[_random.nextInt(prefixes.length)];
    final number = _random.nextInt(90000000) + 10000000; // 8-digit number
    return '+91 $prefix$number';
  }

  String _generateEmail(String firstName, String lastName) {
    final domains = ['gmail.com', 'yahoo.com', 'outlook.com', 'abta.com'];
    final domain = domains[_random.nextInt(domains.length)];
    return '${firstName.toLowerCase()}.${lastName.toLowerCase()}@$domain';
  }

  String _generateAddress() {
    final streetNumbers = [1, 2, 3, 5, 7, 10, 12, 15, 18, 20, 25, 30];
    final streetNames = [
      'Main Road',
      'Market Street',
      'Station Road',
      'Bus Stand Road',
      'Temple Street'
    ];
    final areas = ['Sector', 'Block', 'Phase', 'Area', 'Colony', 'Nagar'];

    final streetNumber = streetNumbers[_random.nextInt(streetNumbers.length)];
    final streetName = streetNames[_random.nextInt(streetNames.length)];
    final area = areas[_random.nextInt(areas.length)];
    final city = _cities[_random.nextInt(_cities.length)];
    final state = _states[_random.nextInt(_states.length)];
    final pincode = _random.nextInt(900000) + 100000;

    return '$streetNumber, $streetName, $area ${_random.nextInt(20) + 1}, $city, $state - $pincode';
  }

  String _generateAadhaarNumber() {
    final digits = List.generate(12, (index) => _random.nextInt(10));
    return digits.join();
  }

  String _generatePanNumber() {
    final letters1 = List.generate(
        5, (index) => String.fromCharCode(65 + _random.nextInt(26)));
    final digits = List.generate(4, (index) => _random.nextInt(10));
    final letter2 = String.fromCharCode(65 + _random.nextInt(26));
    return '${letters1.join()}${digits.join()}$letter2';
  }

  String _generateLicenseNumber() {
    final stateCode =
        ['MH', 'GJ', 'RJ', 'PB', 'HR', 'UP', 'MP', 'KA'][_random.nextInt(8)];
    final rtoCode = _random.nextInt(99) + 1;
    final year = _random.nextInt(24) + 2000;
    final number = _random.nextInt(9999999) + 1000000;
    return '$stateCode${rtoCode.toString().padLeft(2, '0')}$year$number';
  }

  String _generateGstNumber() {
    final stateCode = _random.nextInt(37) + 1;
    final pan = _generatePanNumber();
    final entityCode = _random.nextInt(10);
    final checkDigit = _random.nextInt(10);
    return '${stateCode.toString().padLeft(2, '0')}$pan${entityCode}Z$checkDigit';
  }

  String _generateBrokerLicenseNumber() {
    final prefix = 'BR';
    final stateCode = ['MH', 'GJ', 'DL', 'KA', 'TN'][_random.nextInt(5)];
    final number = _random.nextInt(999999) + 100000;
    return '$prefix$stateCode$number';
  }

  String _generateTransportLicenseNumber() {
    final prefix = 'TL';
    final stateCode = ['MH', 'GJ', 'DL', 'KA', 'TN'][_random.nextInt(5)];
    final number = _random.nextInt(999999) + 100000;
    return '$prefix$stateCode$number';
  }

  String _generateBusinessRegNumber() {
    final prefix = 'BRN';
    final year = _random.nextInt(10) + 2015;
    final number = _random.nextInt(999999) + 100000;
    return '$prefix$year$number';
  }

  String _generateCompanyName() {
    final prefix = _companyPrefixes[_random.nextInt(_companyPrefixes.length)];
    final suffix = _companySuffixes[_random.nextInt(_companySuffixes.length)];
    return '$prefix $suffix';
  }

  String _generateReferenceName() {
    final firstName = _firstNames[_random.nextInt(_firstNames.length)];
    final lastName = _lastNames[_random.nextInt(_lastNames.length)];
    return '$firstName $lastName';
  }

  String _getRandomSource() {
    final sources = [
      'Google Search',
      'Social Media',
      'Friend/Colleague',
      'Advertisement',
      'Transport Hub',
      'Other'
    ];
    return sources[_random.nextInt(sources.length)];
  }

  String _getRandomVerificationStatus() {
    final statuses = ['pending', 'verified', 'in_review'];
    final weights = [30, 60, 10]; // 60% verified, 30% pending, 10% in_review
    final totalWeight = weights.fold(0, (sum, weight) => sum + weight);
    final randomValue = _random.nextInt(totalWeight);

    int currentWeight = 0;
    for (int i = 0; i < statuses.length; i++) {
      currentWeight += weights[i];
      if (randomValue < currentWeight) {
        return statuses[i];
      }
    }
    return statuses.first;
  }

  List<String> _getRandomSubset<T>(List<T> list, int minCount, int maxCount) {
    final count = _random.nextInt(maxCount - minCount + 1) + minCount;
    final shuffled = List<T>.from(list)..shuffle(_random);
    return shuffled.take(count).map((e) => e.toString()).toList();
  }

  List<Map<String, String>> _generateOperatingRoutes() {
    final routes = <Map<String, String>>[];
    final routeCount = _random.nextInt(5) + 2; // 2-6 routes

    for (int i = 0; i < routeCount; i++) {
      final fromCity = _cities[_random.nextInt(_cities.length)];
      var toCity = _cities[_random.nextInt(_cities.length)];
      while (toCity == fromCity) {
        toCity = _cities[_random.nextInt(_cities.length)];
      }

      routes.add({
        'from': fromCity,
        'to': toCity,
        'distance': '${_random.nextInt(1500) + 100} km',
        'avgTime': '${_random.nextInt(24) + 2} hours'
      });
    }

    return routes;
  }

  Future<void> _writeToFile(Directory directory, String filename,
      List<Map<String, dynamic>> data) async {
    final file = File('${directory.path}/$filename');
    await file.writeAsString(_formatJson(data));
  }

  String _formatJson(List<Map<String, dynamic>> data) {
    final buffer = StringBuffer();
    buffer.writeln('{');
    buffer.writeln('  "metadata": {');
    buffer.writeln('    "generatedAt": "${DateTime.now().toIso8601String()}",');
    buffer.writeln('    "totalRecords": ${data.length},');
    buffer.writeln('    "description": "ABTA Registration Test Data",');
    buffer.writeln('    "version": "1.0"');
    buffer.writeln('  },');
    buffer.writeln('  "registrations": [');

    for (int i = 0; i < data.length; i++) {
      buffer.writeln(
          '    ${_formatJsonObject(data[i], 2)}${i < data.length - 1 ? ',' : ''}');
    }

    buffer.writeln('  ]');
    buffer.writeln('}');
    return buffer.toString();
  }

  String _formatJsonObject(Map<String, dynamic> obj, int indent) {
    final spaces = '  ' * indent;
    final buffer = StringBuffer();
    buffer.writeln('{');

    final entries = obj.entries.toList();
    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final key = entry.key;
      final value = entry.value;

      buffer.write('$spaces  "$key": ');

      if (value is String) {
        buffer.write('"${value.replaceAll('"', '\\"')}"');
      } else if (value is List) {
        buffer.write('[');
        for (int j = 0; j < value.length; j++) {
          if (value[j] is String) {
            buffer.write('"${value[j]}"');
          } else {
            buffer.write('${value[j]}');
          }
          if (j < value.length - 1) buffer.write(', ');
        }
        buffer.write(']');
      } else if (value is Map) {
        buffer.write(
            _formatJsonObject(value as Map<String, dynamic>, indent + 1));
      } else {
        buffer.write('$value');
      }

      if (i < entries.length - 1) buffer.write(',');
      buffer.writeln();
    }

    buffer.write('$spaces}');
    return buffer.toString();
  }

  Future<void> _generateSummary(Directory directory) async {
    final summary = {
      'metadata': {
        'generatedAt': DateTime.now().toIso8601String(),
        'description': 'ABTA Registration Test Data Summary',
        'version': '1.0'
      },
      'summary': {
        'totalUsers': 140,
        'drivers': 50,
        'fleetOwners': 30,
        'brokers': 25,
        'transporters': 20,
        'multiRoleUsers': 15
      },
      'files': [
        'drivers_registration_data.json',
        'fleet_owners_registration_data.json',
        'brokers_registration_data.json',
        'transporters_registration_data.json',
        'multi_role_registration_data.json'
      ],
      'dataStructure': {
        'commonFields': [
          'fullName',
          'phoneNumber',
          'email',
          'languagesSpoken',
          'yearsInTransport',
          'reference1Name',
          'reference1Contact',
          'reference2Name',
          'reference2Contact'
        ],
        'driverFields': [
          'homeAddress',
          'aadhaarNumber',
          'drivingLicenseNumber',
          'truckTypePreference',
          'drivingExperience',
          'policeVerification'
        ],
        'businessFields': [
          'gstNumber',
          'businessAddress',
          'panNumber',
          'companyName',
          'branchOffices'
        ],
        'fleetOwnerFields': ['numberOfTrucks', 'vehicleTypesOwned'],
        'brokerFields': [
          'brokerLicenseNumber',
          'operatingRoutes',
          'vehicleTypesHandled'
        ],
        'transporterFields': [
          'transportLicenseNumber',
          'operatingStates',
          'cargoTypes',
          'maxLoadCapacity'
        ]
      }
    };

    final file = File('${directory.path}/registration_data_summary.json');
    await file.writeAsString(_formatJson([summary]));

    print('\n📊 Registration Test Data Summary:');
    print('   📁 Total Files: 6');
    print('   👤 Total Users: 140');
    print('   🚛 Drivers: 50');
    print('   🏢 Fleet Owners: 30');
    print('   🤝 Brokers: 25');
    print('   📦 Transporters: 20');
    print('   🔄 Multi-Role: 15');
  }
}
