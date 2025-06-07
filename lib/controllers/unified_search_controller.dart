import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../models/user_type.dart';
import '../services/navigation_service.dart';
import '../services/demo_data_service.dart';
import '../services/user_database_service.dart';
import '../mixins/searchable_mixin.dart';

class UnifiedSearchController extends GetxController with SearchableMixin {
  final NavigationService _navigationService = Get.find<NavigationService>();
  late final UserDatabaseService _userDatabaseService;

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

    // Initialize UserDatabaseService
    try {
      _userDatabaseService = Get.find<UserDatabaseService>();
    } catch (e) {
      debugPrint('UserDatabaseService not found, creating new instance');
      _userDatabaseService = Get.put(UserDatabaseService());
    }

    // Get user type from arguments if provided
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null && args['userType'] != null) {
      currentUserType.value = args['userType'] as UserType;
    }

    // Initialize searchable functionality with isolated state
    initializeSearchable([], type: currentUserType.value);

    // Listen for search query changes with debouncing
    searchController.addListener(() {
      searchQuery.value = searchController.text;
      // Only update search service if this controller is active
      if (Get.currentRoute.contains('unified_search')) {
        searchService.setSearchQuery(searchController.text);
      }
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
    // Reset search service state when closing
    try {
      searchService.reset();
    } catch (e) {
      debugPrint('Error resetting search service: $e');
    }
    searchController.dispose();
    super.onClose();
  }

  @override
  void onReady() {
    super.onReady();
    // Ensure search service is in clean state
    try {
      searchService.reset();
    } catch (e) {
      debugPrint('Error resetting search service on ready: $e');
    }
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
    // Only update search service if this controller is active
    if (Get.currentRoute.contains('unified_search')) {
      searchService.setSearchQuery(query);
    }
  }

  /// Clear search results and query
  void clearSearch() {
    searchResults.clear();
    hasSearched.value = false;
    searchController.clear();
    searchQuery.value = '';
    // Only reset search service if this controller is active
    if (Get.currentRoute.contains('unified_search')) {
      try {
        searchService.reset();
      } catch (e) {
        debugPrint('Error resetting search service: $e');
      }
    }
  }

  /// Load initial data to show users immediately
  Future<void> loadInitialData() async {
    await searchUsers();
  }

  /// Perform search for users
  Future<void> searchUsers() async {
    if (currentUserType.value == null) return;

    debugPrint('Starting search for ${currentUserType.value?.displayName}');
    isLoading.value = true;
    hasSearched.value = true;

    try {
      List<Map<String, dynamic>> results;

      // Check if there's a search query
      if (searchQuery.value.isNotEmpty) {
        debugPrint('Searching with query: ${searchQuery.value}');
        // Search users by query and user type
        results = await _userDatabaseService.searchUsers(
          searchQuery.value,
          userType: currentUserType.value,
        );
      } else {
        debugPrint('Getting all users by type: ${currentUserType.value}');
        // Get all users by type
        results =
            await _userDatabaseService.getUsersByType(currentUserType.value!);
      }

      debugPrint('Raw results from Firebase: ${results.length} users');

      // Transform the data for display
      final transformedResults = results.map((userData) {
        return _userDatabaseService.transformUserForDisplay(userData);
      }).toList();

      debugPrint('Transformed results: ${transformedResults.length} users');

      // If no real data found, fall back to demo data for development
      if (transformedResults.isEmpty) {
        debugPrint('No Firebase data found, using demo data');
        final demoResults = DemoDataService.getDataForUserType(
          currentUserType.value!,
          count: 10,
        );

        Get.snackbar(
          'Notice',
          'No users found in database. Showing demo data.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.withValues(alpha: 0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );

        updateData(demoResults);
      } else {
        debugPrint('Using Firebase data: ${transformedResults.length} users');
        // Update original data which will trigger filtering
        updateData(transformedResults);

        Get.snackbar(
          'Success',
          'Found ${transformedResults.length} ${currentUserType.value?.displayName}(s) from database',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withValues(alpha: 0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('Error in searchUsers: $e');
      debugPrint('Stack trace: $stackTrace');

      // Handle error - fall back to demo data
      final demoResults = DemoDataService.getDataForUserType(
        currentUserType.value!,
        count: 10,
      );

      updateData(demoResults);

      Get.snackbar(
        'Error',
        'Failed to fetch users from database. Showing demo data: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Navigate to user details
  void navigateToUserDetails(Map<String, dynamic> userData) {
    // Clear search state before navigation
    try {
      searchService.reset();
    } catch (e) {
      debugPrint('Error resetting search service before navigation: $e');
    }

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

  /// Navigate to user type specific results view
  void navigateToResultsView() {
    // Clear search state before navigation
    try {
      searchService.reset();
    } catch (e) {
      debugPrint('Error resetting search service before navigation: $e');
    }

    switch (currentUserType.value) {
      case UserType.truckOwner:
        _navigationService.navigateTo('/drivers');
        break;
      case UserType.fleetOwner:
        _navigationService.navigateTo('/fleet-owners');
        break;
      case UserType.broker:
        _navigationService.navigateTo('/brokers');
        break;
      case UserType.transporter:
        _navigationService.navigateTo('/transporters');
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
