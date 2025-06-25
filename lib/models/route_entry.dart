/// Model for individual route entry
class RouteEntry {
  final String fromCity;
  final String toCity;
  final String id;

  const RouteEntry({
    required this.fromCity,
    required this.toCity,
    required this.id,
  });

  /// Create a route entry from Map
  factory RouteEntry.fromMap(Map<String, dynamic> map) {
    return RouteEntry(
      fromCity: map['fromCity'] ?? '',
      toCity: map['toCity'] ?? '',
      id: map['id'] ?? '',
    );
  }

  /// Create route entry from legacy string format (e.g., "Mumbai-Delhi")
  factory RouteEntry.fromLegacyString(String routeString) {
    final parts = routeString.split('-');
    if (parts.length >= 2) {
      return RouteEntry(
        fromCity: parts[0].trim(),
        toCity: parts[1].trim(),
        id: DateTime.now().millisecondsSinceEpoch.toString(),
      );
    }
    return RouteEntry(
      fromCity: routeString,
      toCity: '',
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }

  /// Convert route entry to Map
  Map<String, dynamic> toMap() {
    return {
      'fromCity': fromCity,
      'toCity': toCity,
      'id': id,
    };
  }

  /// Convert to legacy string format for backward compatibility
  String toLegacyString() => '$fromCity-$toCity';

  /// Get display string for route
  String get displayString => '$fromCity → $toCity';

  /// Check if route is valid (both cities selected and different)
  bool get isValid =>
      fromCity.isNotEmpty && toCity.isNotEmpty && fromCity != toCity;

  /// Create a copy with updated values
  RouteEntry copyWith({
    String? fromCity,
    String? toCity,
    String? id,
  }) {
    return RouteEntry(
      fromCity: fromCity ?? this.fromCity,
      toCity: toCity ?? this.toCity,
      id: id ?? this.id,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RouteEntry &&
        other.fromCity == fromCity &&
        other.toCity == toCity &&
        other.id == id;
  }

  @override
  int get hashCode => fromCity.hashCode ^ toCity.hashCode ^ id.hashCode;

  @override
  String toString() {
    try {
      return displayString;
    } catch (e) {
      // Fallback to a safe string representation
      return 'Route(${fromCity ?? 'Unknown'} → ${toCity ?? 'Unknown'})';
    }
  }

  /// Helper methods for handling mixed data formats
  static List<RouteEntry> fromMixedList(List<dynamic> routes) {
    return routes.map((route) {
      if (route is Map<String, dynamic>) {
        return RouteEntry.fromMap(route);
      } else if (route is String) {
        return RouteEntry.fromLegacyString(route);
      } else {
        return RouteEntry.fromLegacyString(route.toString());
      }
    }).toList();
  }

  /// Convert list of RouteEntry to legacy string format
  static List<String> toLegacyStringList(List<RouteEntry> routes) {
    return routes.map((route) => route.toLegacyString()).toList();
  }

  /// Convert list of RouteEntry to Map format
  static List<Map<String, dynamic>> toMapList(List<RouteEntry> routes) {
    return routes.map((route) => route.toMap()).toList();
  }
}
