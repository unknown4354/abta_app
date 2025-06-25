import 'dart:math';
import '../models/user_type.dart';

class DemoDataService {
  static final Random _random = Random();

  // Indian cities for location data
  static const List<String> _cities = [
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
    'Thane, Maharashtra',
    'Bhopal, Madhya Pradesh',
    'Visakhapatnam, Andhra Pradesh',
    'Pimpri-Chinchwad, Maharashtra',
    'Patna, Bihar',
    'Vadodara, Gujarat',
  ];

  // Common Indian first names
  static const List<String> _firstNames = [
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
    'Shyam'
  ];

  // Common Indian last names
  static const List<String> _lastNames = [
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
    'Sethi',
    'Khanna',
    'Sinha',
    'Jha'
  ];

  // Company names for businesses
  static const List<String> _companyPrefixes = [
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
    'Star',
    'Crown',
    'Royal',
    'Diamond',
    'Gold',
    'Silver',
    'Fast',
    'Quick',
    'Smart',
    'Pro',
    'Max',
    'Plus',
    'Advanced'
  ];

  static const List<String> _companySuffixes = [
    'Logistics',
    'Transport',
    'Cargo',
    'Express',
    'Solutions',
    'Services',
    'Freight',
    'Movers',
    'Carriers',
    'Systems',
    'Networks',
    'Operations',
    'Lines',
    'Fleet',
    'Motors',
    'Trucking',
    'Shipping',
    'Delivery'
  ];

  // Vehicle types
  static const List<String> _vehicleTypes = [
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

    // Brand Names (Legacy)
    'Eicher',
    'Tata Ace',
    'Ashok Leyland',
    'Bharat Benz',
    'Mahindra Bolero'
  ];

  // Specializations for brokers
  static const List<String> _specializations = [
    'International Freight',
    'Domestic Cargo',
    'Heavy Machinery',
    'Perishables',
    'Chemical Transport',
    'Construction Materials',
    'Electronics',
    'Textiles',
    'Pharmaceuticals',
    'Automotive Parts',
    'Consumer Goods',
    'Industrial Equipment',
    'Agricultural Products',
    'Petroleum Products',
    'Steel & Metals'
  ];

  // Service types for transporters
  static const List<String> _serviceTypes = [
    'Door-to-Door',
    'Warehouse to Warehouse',
    'Express Delivery',
    'Bulk Transport',
    'Part Load',
    'Full Load',
    'Temperature Controlled',
    'Hazmat Transport',
    'Oversized Cargo',
    'Last Mile Delivery',
    'Cross Docking',
    'Distribution',
    'Supply Chain',
    'E-commerce Logistics'
  ];

  // Routes
  static const List<String> _routes = [
    'Mumbai-Delhi',
    'Chennai-Bangalore',
    'Kolkata-Delhi',
    'Pune-Mumbai',
    'Ahmedabad-Mumbai',
    'Hyderabad-Chennai',
    'Jaipur-Delhi',
    'Surat-Mumbai',
    'Delhi-Lucknow',
    'Bangalore-Hyderabad',
    'Mumbai-Pune',
    'Delhi-Chandigarh',
    'Chennai-Coimbatore',
    'Kolkata-Bhubaneswar',
    'Ahmedabad-Rajkot',
    'Mumbai-Goa',
    'Delhi-Agra',
    'Bangalore-Mysore',
    'Chennai-Pondicherry',
    'Pan India',
    'North India',
    'South India',
    'West India',
    'East India'
  ];

  /// Generate driver data
  static List<Map<String, dynamic>> generateDrivers(int count) {
    return List.generate(count, (index) {
      final firstName = _firstNames[_random.nextInt(_firstNames.length)];
      final lastName = _lastNames[_random.nextInt(_lastNames.length)];
      final experience = _random.nextInt(20) + 1;
      final rating = (3.0 + _random.nextDouble() * 2.0);
      final verified = _random.nextBool();

      return {
        'id': 'driver_$index',
        'name': '$firstName $lastName',
        'location': _cities[_random.nextInt(_cities.length)],
        'rating': double.parse(rating.toStringAsFixed(1)),
        'experience': experience,
        'verified': verified,
        'vehicleType': _vehicleTypes[_random.nextInt(_vehicleTypes.length)],
        'licenseNumber':
            'DL${_random.nextInt(99999999).toString().padLeft(8, '0')}',
        'phone': '+91${_random.nextInt(900000000) + 7000000000}',
        'routes': [
          _routes[_random.nextInt(_routes.length)],
          if (_random.nextBool()) _routes[_random.nextInt(_routes.length)],
        ],
        'available': _random.nextBool(),
        'languages': _getRandomLanguages(),
        'joinedDate':
            DateTime.now().subtract(Duration(days: _random.nextInt(365 * 5))),
        'totalTrips': _random.nextInt(500) + 10,
        'lastActive':
            DateTime.now().subtract(Duration(hours: _random.nextInt(48))),
      };
    });
  }

  /// Generate fleet owner data
  static List<Map<String, dynamic>> generateFleetOwners(int count) {
    return List.generate(count, (index) {
      final companyPrefix =
          _companyPrefixes[_random.nextInt(_companyPrefixes.length)];
      final companySuffix =
          _companySuffixes[_random.nextInt(_companySuffixes.length)];
      final experience = _random.nextInt(25) + 1;
      final rating = (3.0 + _random.nextDouble() * 2.0);
      final verified = _random.nextBool();
      final fleetSize = _random.nextInt(200) + 5;

      return {
        'id': 'fleet_$index',
        'name': '$companyPrefix $companySuffix',
        'location': _cities[_random.nextInt(_cities.length)],
        'rating': double.parse(rating.toStringAsFixed(1)),
        'experience': experience,
        'verified': verified,
        'fleetSize': fleetSize,
        'totalVehicles': fleetSize,
        'phone': '+91${_random.nextInt(900000000) + 7000000000}',
        'email':
            '${companyPrefix.toLowerCase()}${companySuffix.toLowerCase()}@example.com',
        'vehicleTypes': _getRandomVehicleTypes(),
        'operatingRoutes': _getRandomRoutes(),
        'established':
            DateTime.now().subtract(Duration(days: _random.nextInt(365 * 20))),
        'gstNumber':
            '${_random.nextInt(99)}_AAAAA${_random.nextInt(9999)}_${_random.nextInt(99)}_Z${_random.nextInt(99)}',
        'panNumber': 'AAAAA${_random.nextInt(9999)}A',
        'services': _getRandomServices(),
      };
    });
  }

  /// Generate broker data
  static List<Map<String, dynamic>> generateBrokers(int count) {
    return List.generate(count, (index) {
      final companyPrefix =
          _companyPrefixes[_random.nextInt(_companyPrefixes.length)];
      final companySuffix =
          ['Brokers', 'Trade', 'Commerce', 'Logistics'][_random.nextInt(4)];
      final experience = _random.nextInt(20) + 1;
      final rating = (3.0 + _random.nextDouble() * 2.0);
      final verified = _random.nextBool();

      return {
        'id': 'broker_$index',
        'name': '$companyPrefix $companySuffix',
        'location': _cities[_random.nextInt(_cities.length)],
        'rating': double.parse(rating.toStringAsFixed(1)),
        'experience': experience,
        'verified': verified,
        'specialization':
            _specializations[_random.nextInt(_specializations.length)],
        'phone': '+91${_random.nextInt(900000000) + 7000000000}',
        'email':
            '${companyPrefix.toLowerCase()}${companySuffix.toLowerCase()}@example.com',
        'licenseNumber':
            'BR${_random.nextInt(999999).toString().padLeft(6, '0')}',
        'operatingAreas': _getRandomCities(),
        'clientTypes': _getRandomClientTypes(),
        'commission': '${_random.nextInt(5) + 1}-${_random.nextInt(3) + 8}%',
        'established':
            DateTime.now().subtract(Duration(days: _random.nextInt(365 * 15))),
        'totalDeals': _random.nextInt(1000) + 50,
      };
    });
  }

  /// Generate transporter data
  static List<Map<String, dynamic>> generateTransporters(int count) {
    return List.generate(count, (index) {
      final companyPrefix =
          _companyPrefixes[_random.nextInt(_companyPrefixes.length)];
      final companySuffix =
          _companySuffixes[_random.nextInt(_companySuffixes.length)];
      final experience = _random.nextInt(20) + 1;
      final rating = (3.0 + _random.nextDouble() * 2.0);
      final verified = _random.nextBool();

      return {
        'id': 'transporter_$index',
        'name': '$companyPrefix $companySuffix Pvt Ltd',
        'location': _cities[_random.nextInt(_cities.length)],
        'rating': double.parse(rating.toStringAsFixed(1)),
        'experience': experience,
        'verified': verified,
        'serviceType': _serviceTypes[_random.nextInt(_serviceTypes.length)],
        'transportType': _getRandomTransportType(),
        'phone': '+91${_random.nextInt(900000000) + 7000000000}',
        'email':
            '${companyPrefix.toLowerCase()}${companySuffix.toLowerCase()}@example.com',
        'licenseNumber':
            'TR${_random.nextInt(999999).toString().padLeft(6, '0')}',
        'serviceAreas': _getRandomCities(),
        'vehicleCapacity': '${_random.nextInt(30) + 1} MT',
        'specialEquipment': _getRandomSpecialEquipment(),
        'established':
            DateTime.now().subtract(Duration(days: _random.nextInt(365 * 15))),
        'completedShipments': _random.nextInt(2000) + 100,
      };
    });
  }

  /// Get data for specific user type
  static List<Map<String, dynamic>> getDataForUserType(UserType userType,
      {int count = 20}) {
    List<Map<String, dynamic>> data;

    switch (userType) {
      case UserType.driver:
        data = generateDrivers(count);
        break;
      case UserType.fleetOwner:
        data = generateFleetOwners(count);
        break;
      case UserType.broker:
        data = generateBrokers(count);
        break;
      case UserType.transporter:
        data = generateTransporters(count);
        break;
    }

    // Ensure all generated data has proper userType fields
    return data.map((item) {
      item['userType'] = userType.toString();
      item['userTypeDisplay'] = userType.displayName;
      return item;
    }).toList();
  }

  // Helper methods
  static List<String> _getRandomLanguages() {
    const languages = [
      'Hindi',
      'English',
      'Tamil',
      'Telugu',
      'Marathi',
      'Gujarati',
      'Bengali',
      'Kannada'
    ];
    final count = _random.nextInt(3) + 1;
    final selected = <String>[];
    for (int i = 0; i < count; i++) {
      final lang = languages[_random.nextInt(languages.length)];
      if (!selected.contains(lang)) {
        selected.add(lang);
      }
    }
    return selected;
  }

  static List<String> _getRandomVehicleTypes() {
    final count = _random.nextInt(4) + 1;
    final selected = <String>[];
    for (int i = 0; i < count; i++) {
      final type = _vehicleTypes[_random.nextInt(_vehicleTypes.length)];
      if (!selected.contains(type)) {
        selected.add(type);
      }
    }
    return selected;
  }

  static List<String> _getRandomRoutes() {
    final count = _random.nextInt(5) + 1;
    final selected = <String>[];
    for (int i = 0; i < count; i++) {
      final route = _routes[_random.nextInt(_routes.length)];
      if (!selected.contains(route)) {
        selected.add(route);
      }
    }
    return selected;
  }

  static List<String> _getRandomCities() {
    final count = _random.nextInt(6) + 2;
    final selected = <String>[];
    for (int i = 0; i < count; i++) {
      final city = _cities[_random.nextInt(_cities.length)];
      if (!selected.contains(city)) {
        selected.add(city);
      }
    }
    return selected;
  }

  static List<String> _getRandomServices() {
    const services = [
      'Full Truck Load',
      'Part Load',
      'Express Delivery',
      'Warehousing',
      'Insurance',
      'Tracking',
      '24/7 Support',
      'Loading/Unloading'
    ];
    final count = _random.nextInt(4) + 2;
    final selected = <String>[];
    for (int i = 0; i < count; i++) {
      final service = services[_random.nextInt(services.length)];
      if (!selected.contains(service)) {
        selected.add(service);
      }
    }
    return selected;
  }

  static List<String> _getRandomClientTypes() {
    const types = [
      'Manufacturers',
      'Distributors',
      'Retailers',
      'E-commerce',
      'Construction',
      'Agriculture',
      'Pharmaceuticals',
      'FMCG'
    ];
    final count = _random.nextInt(3) + 1;
    final selected = <String>[];
    for (int i = 0; i < count; i++) {
      final type = types[_random.nextInt(types.length)];
      if (!selected.contains(type)) {
        selected.add(type);
      }
    }
    return selected;
  }

  static String _getRandomTransportType() {
    const types = [
      'General Transport',
      'Cold Chain',
      'Hazardous Materials',
      'Oversized Cargo',
      'Express Delivery',
      'Bulk Transport'
    ];
    return types[_random.nextInt(types.length)];
  }

  static List<String> _getRandomSpecialEquipment() {
    const equipment = [
      'GPS Tracking',
      'Temperature Control',
      'Hydraulic Lifting',
      'Security Systems',
      'Real-time Monitoring',
      'Digital Weighbridge'
    ];
    final count = _random.nextInt(3) + 1;
    final selected = <String>[];
    for (int i = 0; i < count; i++) {
      final equip = equipment[_random.nextInt(equipment.length)];
      if (!selected.contains(equip)) {
        selected.add(equip);
      }
    }
    return selected;
  }
}
