import 'package:flutter_test/flutter_test.dart';
import '../lib/models/route_entry.dart';
import '../lib/models/india_cities.dart';
import '../lib/services/route_data_service.dart';

void main() {
  group('Route Functionality Tests', () {
    test('RouteEntry creation and validation', () {
      final route = RouteEntry(
        fromCity: 'Mumbai, Maharashtra',
        toCity: 'Delhi, Delhi',
        id: '1',
      );

      expect(route.isValid, true);
      expect(route.displayString, 'Mumbai, Maharashtra → Delhi, Delhi');
      expect(route.toLegacyString(), 'Mumbai, Maharashtra-Delhi, Delhi');
    });

    test('RouteEntry from legacy string', () {
      final route = RouteEntry.fromLegacyString('Mumbai-Delhi');

      expect(route.fromCity, 'Mumbai');
      expect(route.toCity, 'Delhi');
      expect(route.isValid, true);
    });

    test('India cities list is not empty', () {
      expect(IndiaCities.allCities, isNotEmpty);
      expect(IndiaCities.allCities.length, greaterThan(500));

      // Verify some major cities are included
      expect(
          IndiaCities.allCities.any((city) => city.contains('Mumbai')), true);
      expect(IndiaCities.allCities.any((city) => city.contains('Delhi')), true);
      expect(IndiaCities.allCities.any((city) => city.contains('Bengaluru')),
          true);
    });

    test('RouteDataService duplicate detection', () {
      final routes = [
        RouteEntry(
            fromCity: 'Mumbai, Maharashtra', toCity: 'Delhi, Delhi', id: '1'),
        RouteEntry(
            fromCity: 'Chennai, Tamil Nadu',
            toCity: 'Kolkata, West Bengal',
            id: '2'),
      ];

      final newRoute1 = RouteEntry(
          fromCity: 'Mumbai, Maharashtra', toCity: 'Delhi, Delhi', id: '3');
      final newRoute2 = RouteEntry(
          fromCity: 'Delhi, Delhi', toCity: 'Mumbai, Maharashtra', id: '4');
      final newRoute3 = RouteEntry(
          fromCity: 'Pune, Maharashtra', toCity: 'Ahmedabad, Gujarat', id: '5');

      expect(RouteDataService.routeExists(routes, newRoute1), true);
      expect(RouteDataService.routeExists(routes, newRoute2),
          true); // Reverse route
      expect(RouteDataService.routeExists(routes, newRoute3), false);
    });

    test('RouteDataService mixed data parsing', () {
      final mixedData = [
        'Mumbai-Delhi',
        {
          'fromCity': 'Chennai, Tamil Nadu',
          'toCity': 'Kolkata, West Bengal',
          'id': '1'
        },
        'Pune-Ahmedabad',
      ];

      final routes = RouteDataService.parseOperatingRoutes(mixedData);

      expect(routes.length, 3);
      expect(routes[0].fromCity, 'Mumbai');
      expect(routes[0].toCity, 'Delhi');
      expect(routes[1].fromCity, 'Chennai, Tamil Nadu');
      expect(routes[1].toCity, 'Kolkata, West Bengal');
    });

    test('Route validation', () {
      final routes = [
        RouteEntry(
            fromCity: 'Mumbai, Maharashtra', toCity: 'Delhi, Delhi', id: '1'),
        RouteEntry(fromCity: '', toCity: 'Delhi, Delhi', id: '2'), // Invalid
        RouteEntry(
            fromCity: 'Mumbai, Maharashtra',
            toCity: 'Delhi, Delhi',
            id: '3'), // Duplicate
      ];

      final errors = RouteDataService.validateRoutes(routes);
      expect(errors, isNotEmpty);
    });

    test('Route search functionality', () {
      final routes = [
        RouteEntry(
            fromCity: 'Mumbai, Maharashtra', toCity: 'Delhi, Delhi', id: '1'),
        RouteEntry(
            fromCity: 'Chennai, Tamil Nadu',
            toCity: 'Bengaluru, Karnataka',
            id: '2'),
        RouteEntry(
            fromCity: 'Kolkata, West Bengal',
            toCity: 'Pune, Maharashtra',
            id: '3'),
      ];

      final mumbaiRoutes = RouteDataService.filterRoutes(routes, 'Mumbai');
      expect(mumbaiRoutes.length, 1);

      final maharashtraRoutes =
          RouteDataService.filterRoutes(routes, 'Maharashtra');
      expect(maharashtraRoutes.length, 2);
    });
  });
}
