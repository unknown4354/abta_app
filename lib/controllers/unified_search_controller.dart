import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/user_type.dart';
import '../services/navigation_service.dart';

class UnifiedSearchController extends GetxController {
  final NavigationService _navigationService = Get.find<NavigationService>();

  // Reactive variables
  final Rx<UserType?> currentUserType = UserType.truckOwner.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool hasSearched = false.obs;
  final RxList<Map<String, dynamic>> searchResults =
      <Map<String, dynamic>>[].obs;

  // Controllers
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();

    // Get user type from arguments if provided
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null && args['userType'] != null) {
      currentUserType.value = args['userType'] as UserType;
    }

    // Listen for search query changes
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  /// Set the current user type and clear search results
  void setUserType(UserType userType) {
    currentUserType.value = userType;
    clearSearch();
  }

  /// Update search query
  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  /// Clear search results and query
  void clearSearch() {
    searchResults.clear();
    hasSearched.value = false;
    searchController.clear();
    searchQuery.value = '';
  }

  /// Perform search for users
  Future<void> searchUsers() async {
    if (currentUserType.value == null) return;

    isLoading.value = true;
    hasSearched.value = true;

    try {
      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));

      // Generate mock data based on user type and search query
      final results = _generateMockResults(
        currentUserType.value!,
        searchQuery.value,
      );

      searchResults.value = results;
    } catch (e) {
      // Handle error
      Get.snackbar(
        'Error',
        'Failed to search users. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Generate mock search results
  List<Map<String, dynamic>> _generateMockResults(
      UserType userType, String query) {
    final baseResults = _getBaseResultsForUserType(userType);

    // Filter results based on search query
    if (query.isEmpty) {
      return baseResults;
    }

    final lowercaseQuery = query.toLowerCase();
    return baseResults.where((result) {
      final name = result['name']?.toString().toLowerCase() ?? '';
      final location = result['location']?.toString().toLowerCase() ?? '';
      return name.contains(lowercaseQuery) || location.contains(lowercaseQuery);
    }).toList();
  }

  /// Get base mock results for each user type
  List<Map<String, dynamic>> _getBaseResultsForUserType(UserType userType) {
    switch (userType) {
      case UserType.truckOwner:
        return [
          {
            'name': 'Rajesh Kumar',
            'location': 'Mumbai, Maharashtra',
            'rating': 4.8,
            'experience': 8,
            'verified': true,
            'vehicleType': 'Heavy Truck',
          },
          {
            'name': 'Suresh Patel',
            'location': 'Delhi, Delhi',
            'rating': 4.5,
            'experience': 5,
            'verified': true,
            'vehicleType': 'Medium Truck',
          },
          {
            'name': 'Mohammed Ali',
            'location': 'Bangalore, Karnataka',
            'rating': 4.2,
            'experience': 12,
            'verified': false,
            'vehicleType': 'Light Truck',
          },
          {
            'name': 'Amit Singh',
            'location': 'Pune, Maharashtra',
            'rating': 4.6,
            'experience': 7,
            'verified': true,
            'vehicleType': 'Heavy Truck',
          },
        ];

      case UserType.fleetOwner:
        return [
          {
            'name': 'TransLogistics Pvt Ltd',
            'location': 'Chennai, Tamil Nadu',
            'rating': 4.9,
            'experience': 15,
            'verified': true,
            'fleetSize': 45,
          },
          {
            'name': 'Highway Express',
            'location': 'Ahmedabad, Gujarat',
            'rating': 4.4,
            'experience': 8,
            'verified': true,
            'fleetSize': 25,
          },
          {
            'name': 'Cargo Masters',
            'location': 'Kolkata, West Bengal',
            'rating': 4.1,
            'experience': 20,
            'verified': false,
            'fleetSize': 80,
          },
        ];

      case UserType.broker:
        return [
          {
            'name': 'Global Trade Brokers',
            'location': 'Mumbai, Maharashtra',
            'rating': 4.7,
            'experience': 10,
            'verified': true,
            'specialization': 'International Freight',
          },
          {
            'name': 'Indo Logistics',
            'location': 'Delhi, Delhi',
            'rating': 4.3,
            'experience': 6,
            'verified': true,
            'specialization': 'Domestic Cargo',
          },
          {
            'name': 'Express Brokers',
            'location': 'Hyderabad, Telangana',
            'rating': 4.0,
            'experience': 4,
            'verified': false,
            'specialization': 'Heavy Machinery',
          },
        ];

      case UserType.transporter:
        return [
          {
            'name': 'Swift Transport Co.',
            'location': 'Jaipur, Rajasthan',
            'rating': 4.6,
            'experience': 12,
            'verified': true,
            'serviceType': 'Door-to-Door',
          },
          {
            'name': 'Reliable Movers',
            'location': 'Lucknow, Uttar Pradesh',
            'rating': 4.2,
            'experience': 9,
            'verified': true,
            'serviceType': 'Warehouse to Warehouse',
          },
          {
            'name': 'Speed Logistics',
            'location': 'Bhopal, Madhya Pradesh',
            'rating': 3.9,
            'experience': 5,
            'verified': false,
            'serviceType': 'Express Delivery',
          },
        ];
    }
  }

  /// Navigate to user details
  void navigateToUserDetails(Map<String, dynamic> userData) {
    switch (currentUserType.value) {
      case UserType.truckOwner:
        _navigationService.toDriverDetails(userData);
        break;
      case UserType.fleetOwner:
        _navigationService.toFleetOwnerDetails(userData);
        break;
      case UserType.broker:
        _navigationService.toBrokerDetails(userData);
        break;
      case UserType.transporter:
        _navigationService.toTransporterDetails(userData);
        break;
      default:
        break;
    }
  }

  /// Get user type display name
  String get userTypeDisplayName {
    return currentUserType.value?.displayName ?? 'Users';
  }

  /// Check if search has results
  bool get hasResults => searchResults.isNotEmpty;

  /// Get search results count
  int get resultsCount => searchResults.length;
}
