import 'package:flutter/foundation.dart';
import 'user_type.dart';

class User {
  final String id;
  final String name;
  final String email;
  final UserRoles userRoles; // Changed from single UserType to UserRoles
  final Map<String, dynamic> specificFields;
  final bool emailVerified;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.userRoles,
    required this.specificFields,
    this.emailVerified = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Legacy getter for backward compatibility
  UserType get userType => userRoles.primaryRole;

  factory User.fromJson(Map<String, dynamic> json) {
    // Handle both old single userType and new userRoles format
    UserRoles roles;
    if (json['userRoles'] != null) {
      // New format with multiple roles
      final rolesList = (json['userRoles'] as List).cast<String>();
      roles = UserRoles.fromStringList(rolesList);
    } else if (json['userType'] != null) {
      // Legacy format with single role
      final userType = UserType.values.firstWhere(
        (type) => type.toString() == json['userType'],
      );
      roles = UserRoles.single(userType);
    } else {
      // Fallback
      roles = UserRoles.single(UserType.driver);
    }

    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      userRoles: roles,
      specificFields: Map<String, dynamic>.from(json['specificFields']),
      emailVerified: json['emailVerified'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'userType': userType.toString(), // Keep for backward compatibility
      'userRoles': userRoles.roleStrings, // New multi-role format
      'specificFields': specificFields,
      'emailVerified': emailVerified,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    UserRoles? userRoles,
    UserType? userType, // Keep for backward compatibility
    Map<String, dynamic>? specificFields,
    bool? emailVerified,
    DateTime? createdAt,
  }) {
    // Handle backward compatibility
    UserRoles newRoles = userRoles ?? this.userRoles;
    if (userType != null && userRoles == null) {
      newRoles = UserRoles.single(userType);
    }

    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      userRoles: newRoles,
      specificFields: specificFields ?? this.specificFields,
      emailVerified: emailVerified ?? this.emailVerified,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
