import '../models/route_entry.dart';

/// Service for handling route data conversion and management
class RouteDataService {
  RouteDataService._();

  /// Convert operating routes from database format to RouteEntry list
  static List<RouteEntry> parseOperatingRoutes(dynamic routesData) {
    if (routesData == null) return [];

    if (routesData is List) {
      return RouteEntry.fromMixedList(routesData);
    }

    return [];
  }

  /// Convert RouteEntry list to database format
  static List<Map<String, dynamic>> serializeOperatingRoutes(
      List<RouteEntry> routes) {
    return RouteEntry.toMapList(routes);
  }

  /// Convert RouteEntry list to legacy string format for backward compatibility
  static List<String> toLegacyFormat(List<RouteEntry> routes) {
    return RouteEntry.toLegacyStringList(routes);
  }

  /// Get display strings for routes (for UI)
  static List<String> getDisplayStrings(List<RouteEntry> routes) {
    return routes.map((route) => route.displayString).toList();
  }

  /// Check if a route matches a search query
  static bool routeMatchesQuery(RouteEntry route, String query) {
    final lowerQuery = query.toLowerCase();
    return route.fromCity.toLowerCase().contains(lowerQuery) ||
        route.toCity.toLowerCase().contains(lowerQuery) ||
        route.displayString.toLowerCase().contains(lowerQuery) ||
        route.toLegacyString().toLowerCase().contains(lowerQuery);
  }

  /// Filter routes by search query
  static List<RouteEntry> filterRoutes(List<RouteEntry> routes, String query) {
    if (query.isEmpty) return routes;

    return routes.where((route) => routeMatchesQuery(route, query)).toList();
  }

  /// Check if route already exists in list (prevents duplicates)
  static bool routeExists(List<RouteEntry> routes, RouteEntry newRoute) {
    return routes.any((route) =>
        (route.fromCity == newRoute.fromCity &&
            route.toCity == newRoute.toCity) ||
        (route.fromCity == newRoute.toCity &&
            route.toCity == newRoute.fromCity));
  }

  /// Get routes that include a specific city
  static List<RouteEntry> getRoutesForCity(
      List<RouteEntry> routes, String city) {
    return routes
        .where((route) =>
            route.fromCity.toLowerCase().contains(city.toLowerCase()) ||
            route.toCity.toLowerCase().contains(city.toLowerCase()))
        .toList();
  }

  /// Get all unique cities from routes
  static List<String> getUniqueCities(List<RouteEntry> routes) {
    final cities = <String>{};
    for (final route in routes) {
      cities.add(route.fromCity);
      cities.add(route.toCity);
    }
    return cities.toList()..sort();
  }

  /// Validate route data
  static List<String> validateRoutes(List<RouteEntry> routes) {
    final errors = <String>[];

    for (int i = 0; i < routes.length; i++) {
      final route = routes[i];

      if (!route.isValid) {
        errors.add('Route ${i + 1}: Invalid route data');
      }

      // Check for duplicates
      for (int j = i + 1; j < routes.length; j++) {
        final otherRoute = routes[j];
        if ((route.fromCity == otherRoute.fromCity &&
                route.toCity == otherRoute.toCity) ||
            (route.fromCity == otherRoute.toCity &&
                route.toCity == otherRoute.fromCity)) {
          errors.add('Route ${i + 1}: Duplicate route found');
          break;
        }
      }
    }

    return errors;
  }
}
