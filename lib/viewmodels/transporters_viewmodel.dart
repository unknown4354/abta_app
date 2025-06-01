import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../services/navigation_service.dart';

class TransportersViewModel extends GetxController {
  final NavigationService _navigationService = Get.find<NavigationService>();

  // Reactive variables for transporters list
  final RxList<Map<String, dynamic>> transporters =
      <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  // SearchController for search functionality
  final TextEditingController searchController = TextEditingController();

  // Filtered transporters based on search query
  List<Map<String, dynamic>> get filteredTransporters {
    if (searchQuery.value.isEmpty) {
      return transporters;
    }

    final query = searchQuery.value.toLowerCase();
    return transporters.where((transporter) {
      final name = transporter['name']?.toString().toLowerCase() ?? '';
      final location = transporter['location']?.toString().toLowerCase() ?? '';
      return name.contains(query) || location.contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchTransporters();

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

  // Fetch transporters from API/database
  Future<void> fetchTransporters() async {
    isLoading.value = true;
    try {
      // Simulate API call with delay
      await Future.delayed(const Duration(seconds: 1));

      // Sample data - replace with actual API call
      transporters.value = [
        {
          'id': '1',
          'name': 'Acme Logistics',
          'location': 'Johannesburg',
          'rating': 4.5,
          'verified': true,
        },
        {
          'id': '2',
          'name': 'Fast Track Transport',
          'location': 'Cape Town',
          'rating': 4.2,
          'verified': true,
        },
        {
          'id': '3',
          'name': 'Reliable Cargo',
          'location': 'Durban',
          'rating': 4.7,
          'verified': true,
        },
        {
          'id': '4',
          'name': 'Swift Deliveries',
          'location': 'Pretoria',
          'rating': 3.9,
          'verified': true,
        },
      ];
    } catch (e) {
      debugPrint('Error loading verified transporters: $e');
      NavigationService.to.showSnackBar(
        message: 'Failed to load transporters',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // View transporter details
  void viewTransporterDetails(String id) {
    final transporter = transporters.firstWhere(
      (t) => t['id'] == id,
      orElse: () => {},
    );

    if (transporter.isNotEmpty) {
      _navigationService.navigateTo('/transporter-details',
          arguments: {'transporter': transporter});
    }
  }

  // Refresh transporters list
  Future<void> refreshTransporters() async {
    return fetchTransporters();
  }

  // Go back
  void goBack() {
    _navigationService.goBack();
  }
}
