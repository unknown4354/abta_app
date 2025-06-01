import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../services/navigation_service.dart';

class BrokersViewModel extends GetxController {
  final NavigationService _navigationService = Get.find<NavigationService>();

  // Reactive variables for brokers list
  final RxList<Map<String, dynamic>> brokers = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;

  // SearchController for search functionality
  final TextEditingController searchController = TextEditingController();

  // Filtered brokers based on search query
  List<Map<String, dynamic>> get filteredBrokers {
    if (searchQuery.value.isEmpty) {
      return brokers;
    }

    final query = searchQuery.value.toLowerCase();
    return brokers.where((broker) {
      final name = broker['name']?.toString().toLowerCase() ?? '';
      final specialization =
          broker['specialization']?.toString().toLowerCase() ?? '';
      return name.contains(query) || specialization.contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchBrokers();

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

  // Fetch brokers from API/database
  Future<void> fetchBrokers() async {
    isLoading.value = true;
    try {
      // Simulate API call with delay
      await Future.delayed(const Duration(seconds: 1));

      // Sample data - replace with actual API call
      brokers.value = [
        {
          'id': '1',
          'name': 'Global Trade Solutions',
          'specialization': 'International Freight',
          'rating': 4.8,
          'verified': true,
        },
        {
          'id': '2',
          'name': 'Cargo Connect',
          'specialization': 'Domestic Shipping',
          'rating': 4.3,
          'verified': true,
        },
        {
          'id': '3',
          'name': 'Freight Masters',
          'specialization': 'Bulk Transport',
          'rating': 4.6,
          'verified': true,
        },
        {
          'id': '4',
          'name': 'Logistics Link',
          'specialization': 'Commercial Goods',
          'rating': 4.1,
          'verified': true,
        },
      ];
    } catch (e) {
      debugPrint('Error loading verified brokers: $e');
      NavigationService.to.showSnackBar(
        message: 'Failed to load brokers',
        type: SnackBarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // View broker details
  void viewBrokerDetails(String id) {
    final broker = brokers.firstWhere(
      (b) => b['id'] == id,
      orElse: () => {},
    );

    if (broker.isNotEmpty) {
      _navigationService
          .navigateTo('/broker-details', arguments: {'broker': broker});
    }
  }

  // Refresh brokers list
  Future<void> refreshBrokers() async {
    return fetchBrokers();
  }

  // Go back
  void goBack() {
    _navigationService.goBack();
  }
}
