enum UserType {
  driver,
  fleetOwner,
  broker,
  transporter;

  String get displayName {
    switch (this) {
      case UserType.driver:
        return 'Driver';
      case UserType.fleetOwner:
        return 'Fleet Owner';
      case UserType.broker:
        return 'Broker';
      case UserType.transporter:
        return 'Transporter';
    }
  }

  String get description {
    switch (this) {
      case UserType.driver:
        return 'Professional truck drivers providing transportation services';
      case UserType.fleetOwner:
        return 'Manage multiple vehicles and drivers';
      case UserType.broker:
        return 'Connect transporters with customers';
      case UserType.transporter:
        return 'Provide complete logistics solutions';
    }
  }

  List<String> get specificFields {
    switch (this) {
      case UserType.driver:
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

  /// Parse UserType from string
  static UserType? fromString(String? value) {
    if (value == null) return null;
    for (UserType type in UserType.values) {
      if (type.toString() == value || type.name == value) {
        return type;
      }
    }
    return null;
  }
}

/// Class to manage multiple user roles for a user
class UserRoles {
  final Set<UserType> _roles;

  UserRoles(this._roles);

  /// Create UserRoles from a single role (for backward compatibility)
  UserRoles.single(UserType role) : _roles = {role};

  /// Create UserRoles from a list of roles
  UserRoles.fromList(List<UserType> roles) : _roles = roles.toSet();

  /// Create UserRoles from string list (for database storage)
  UserRoles.fromStringList(List<String> roleStrings) : _roles = {} {
    for (String roleString in roleStrings) {
      final role = UserType.fromString(roleString);
      if (role != null) _roles.add(role);
    }
  }

  /// Create UserRoles from a single string (for backward compatibility)
  UserRoles.fromString(String roleString) : _roles = {} {
    final role = UserType.fromString(roleString);
    if (role != null) _roles.add(role);
  }

  /// Get all roles as a set
  Set<UserType> get roles => Set.unmodifiable(_roles);

  /// Get all roles as a list
  List<UserType> get rolesList => _roles.toList();

  /// Get role names as strings for database storage
  List<String> get roleStrings =>
      _roles.map((role) => role.toString()).toList();

  /// Check if user has a specific role
  bool hasRole(UserType role) => _roles.contains(role);

  /// Check if user has any of the specified roles
  bool hasAnyRole(List<UserType> roles) =>
      roles.any((role) => _roles.contains(role));

  /// Check if user has all of the specified roles
  bool hasAllRoles(List<UserType> roles) =>
      roles.every((role) => _roles.contains(role));

  /// Add a role
  void addRole(UserType role) => _roles.add(role);

  /// Remove a role
  void removeRole(UserType role) => _roles.remove(role);

  /// Check if user has multiple roles
  bool get hasMultipleRoles => _roles.length > 1;

  /// Get primary role (first role for display purposes)
  UserType get primaryRole => _roles.first;

  /// Get display string for all roles
  String get displayString {
    if (_roles.isEmpty) return 'No roles';
    if (_roles.length == 1) return _roles.first.displayName;

    final roleNames = _roles.map((role) => role.displayName).toList();
    return roleNames.join(' & ');
  }

  /// Get short display string (max 2 roles shown)
  String get shortDisplayString {
    if (_roles.isEmpty) return 'No roles';
    if (_roles.length == 1) return _roles.first.displayName;
    if (_roles.length == 2) {
      return _roles.map((role) => role.displayName).join(' & ');
    }

    final first = _roles.first.displayName;
    return '$first +${_roles.length - 1} more';
  }

  /// Get all specific fields for all roles
  Map<UserType, List<String>> get allSpecificFields {
    final fields = <UserType, List<String>>{};
    for (UserType role in _roles) {
      fields[role] = role.specificFields;
    }
    return fields;
  }

  /// Get combined specific fields (removing duplicates)
  List<String> get combinedSpecificFields {
    final allFields = <String>{};
    for (UserType role in _roles) {
      allFields.addAll(role.specificFields);
    }
    return allFields.toList();
  }

  /// Check if roles are empty
  bool get isEmpty => _roles.isEmpty;

  /// Check if roles are not empty
  bool get isNotEmpty => _roles.isNotEmpty;

  /// Get number of roles
  int get length => _roles.length;

  @override
  bool operator ==(Object other) {
    if (other is! UserRoles) return false;
    return _roles.length == other._roles.length &&
        _roles.every((role) => other._roles.contains(role));
  }

  @override
  int get hashCode => _roles.hashCode;

  @override
  String toString() => displayString;
}
