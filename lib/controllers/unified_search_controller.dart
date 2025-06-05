import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../models/user_type.dart';
import '../services/navigation_service.dart';
import '../services/demo_data_service.dart';
import '../mixins/searchable_mixin.dart';

class UnifiedSearchController extends GetxController with SearchableMixin {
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

    // Initialize searchable functionality
    initializeSearchable([], type: currentUserType.value);

    // Listen for search query changes
    searchController.addListener(() {
      searchQuery.value = searchController.text;
      searchService.setSearchQuery(searchController.text);
    });

    // Listen for filtered data changes
    ever(filteredData, (data) {
      searchResults.assignAll(data);
    });

    // Load initial data automatically to show users immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadInitialData();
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
    this.userType.value = userType;
    clearSearch();
    // Load new data for the selected user type
    searchUsers();
  }

  /// Update search query
  void updateSearchQuery(String query) {
    searchQuery.value = query;
    searchService.setSearchQuery(query);
  }

  /// Clear search results and query
  void clearSearch() {
    searchResults.clear();
    hasSearched.value = false;
    searchController.clear();
    searchQuery.value = '';
    searchService.reset();
  }

  /// Load initial data to show users immediately
  Future<void> loadInitialData() async {
    await searchUsers();
  }

  /// Perform search for users
  Future<void> searchUsers() async {
    if (currentUserType.value == null) return;

    isLoading.value = true;
    hasSearched.value = true;

    try {
      // Simulate API call delay
      await Future.delayed(const Duration(milliseconds: 800));

      // Generate realistic demo data based on user type
      final results = DemoDataService.getDataForUserType(
        currentUserType.value!,
        count: 25,
      );

      // Update original data which will trigger filtering
      updateData(results);
    } catch (e) {
      // Handle error
      Get.snackbar(
        'Error',
        'Failed to search users. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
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
