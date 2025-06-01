import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../services/navigation_service.dart';
import '../routes/app_routes.dart';

class DirectoryViewModel extends GetxController {
  final NavigationService _navigationService = Get.find<NavigationService>();
  
  // Reactive variables
  final RxInt selectedIndex = 0.obs;
  final RxBool isLoading = false.obs;
  
  // Tab options
  final List<String> tabs = ['Brokers', 'Transporters', 'All'];
  
  @override
  void onInit() {
    super.onInit();
  }
  
  // Change selected tab
  void changeTab(int index) {
    selectedIndex.value = index;
  }
  
  // Navigate to Brokers
  void navigateToBrokers() {
    _navigationService.toBrokers();
  }
  
  // Navigate to Transporters
  void navigateToTransporters() {
    _navigationService.toTransporters();
  }
  
  // Search directory
  void search(String query) {
    // Implementation for search functionality
    if (query.isNotEmpty) {
      isLoading.value = true;
      
      // Simulate search
      Future.delayed(const Duration(milliseconds: 300), () {
        isLoading.value = false;
        
        // Navigate to appropriate page with search results
        if (selectedIndex.value == 0) {
          _navigationService.navigateTo(Routes.BROKERS, arguments: {'searchQuery': query});
        } else if (selectedIndex.value == 1) {
          _navigationService.navigateTo(Routes.TRANSPORTERS, arguments: {'searchQuery': query});
        } else {
          // For "All" tab, you might want to navigate to a dedicated search results page
          _navigationService.navigateTo('/search-results', arguments: {'searchQuery': query, 'type': 'all'});
        }
      });
    }
  }
  
  // Go back
  void goBack() {
    _navigationService.goBack();
  }
} 