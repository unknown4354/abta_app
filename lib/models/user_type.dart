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
          'Vehicle Type'
        ];
      case UserType.fleetOwner:
        return ['Company Name', 'Fleet Size', 'Business Registration Number'];
      case UserType.broker:
        return [
          'Broker License Number',
          'Areas of Operation',
          'Years of Experience'
        ];
      case UserType.transporter:
        return ['Company Name', 'Transport License Number', 'Service Areas'];
    }
  }
}
