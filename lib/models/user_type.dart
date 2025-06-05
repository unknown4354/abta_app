enum UserType {
  truckOwner,
  fleetOwner,
  broker,
  transporter;

  String get displayName {
    switch (this) {
      case UserType.truckOwner:
        return 'Truck Owner';
      case UserType.fleetOwner:
        return 'Fleet Owner';
      case UserType.broker:
        return 'Broker';
      case UserType.transporter:
        return 'Transporter';
    }
  }

  List<String> get specificFields {
    switch (this) {
      case UserType.truckOwner:
        return [
          'Vehicle Registration Number',
          'License Number',
          'Vehicle Type',
          'Years of Experience',
          'Preferred Routes',
          'Languages Spoken'
        ];
      case UserType.fleetOwner:
        return [
          'Company Name',
          'Fleet Size',
          'Business Registration Number',
          'Years of Experience',
          'Operating Areas',
          'Vehicle Types Available'
        ];
      case UserType.broker:
        return [
          'Broker License Number',
          'Areas of Operation',
          'Years of Experience',
          'Specialization',
          'Languages Spoken'
        ];
      case UserType.transporter:
        return [
          'Company Name',
          'Transport License Number',
          'Service Areas',
          'Service Type',
          'Transport Type',
          'Vehicle Capacity',
          'Years of Experience'
        ];
    }
  }
}
