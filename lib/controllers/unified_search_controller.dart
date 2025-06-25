import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/user_type.dart';
import '../services/navigation_service.dart';
import '../services/demo_data_service.dart';
import '../services/user_database_service.dart';
import '../mixins/searchable_mixin.dart';

class UnifiedSearchController extends GetxController with SearchableMixin {
  final NavigationService _navigationService = Get.find<NavigationService>();
  UserDatabaseService? _userDatabaseService;

  // Safe getter for UserDatabaseService
  UserDatabaseService get userDatabaseService {
    _userDatabaseService ??= Get.find<UserDatabaseService>();
    return _userDatabaseService!;
  }

  // Reactive variables
  final Rx<UserType?> currentUserType = UserType.driver.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool hasSearched = false.obs;
  final RxBool autoLoadEnabled = false.obs;
  final RxList<Map<String, dynamic>> searchResults =
      <Map<String, dynamic>>[].obs;

  // Controllers
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();

    // UserDatabaseService will be accessed lazily when needed

    // Get user type and auto-load preference from arguments if provided
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      if (args['userType'] != null) {
        currentUserType.value = args['userType'] as UserType;
      }
      // Check if this navigation came from home tiles (enable auto-load)
      if (args['autoLoad'] == true || args['fromHome'] == true) {
        autoLoadEnabled.value = true;
      }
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

    // Auto-load initial data if enabled (e.g., coming from home tiles)
    if (autoLoadEnabled.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        loadInitialData();
      });
    }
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
    debugPrint(
        'Auto-loading initial data for ${currentUserType.value?.displayName}');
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
        results = await userDatabaseService.searchUsers(
          searchQuery.value,
          userType: currentUserType.value,
        );
      } else {
        debugPrint('Getting all users by type: ${currentUserType.value}');
        // Get all users by type
        results =
            await userDatabaseService.getUsersByType(currentUserType.value!);
      }

      debugPrint('Raw results from Firebase: ${results.length} users');

      // Transform the data for display
      final transformedResults = results.map((userData) {
        return userDatabaseService.transformUserForDisplay(userData);
      }).toList();

      debugPrint('Transformed results: ${transformedResults.length} users');

      // Show message when no real data is found
      if (transformedResults.isEmpty) {
        debugPrint('No Firebase data found');

        // Show appropriate message to user
        if (!autoLoadEnabled.value) {
          Get.snackbar(
            'Info',
            'No ${currentUserType.value?.displayName?.toLowerCase()}s found in database.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.blue.withValues(alpha: 0.8),
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );
        }

        updateData([]); // Show empty list instead of demo data
      } else {
        debugPrint('Using Firebase data: ${transformedResults.length} users');
        // Update original data which will trigger filtering
        updateData(transformedResults);

        // Only show success snackbar if not auto-loading or if manually triggered
        if (!autoLoadEnabled.value || searchQuery.value.isNotEmpty) {
          Get.snackbar(
            'Success',
            'Found ${transformedResults.length} ${currentUserType.value?.displayName}(s) from database',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green.withValues(alpha: 0.8),
            colorText: Colors.white,
            duration: const Duration(seconds: 2),
          );
        }
      }
    } catch (e, stackTrace) {
      debugPrint('Error in searchUsers: $e');
      debugPrint('Stack trace: $stackTrace');

      // Handle error - show empty list instead of demo data
      updateData([]);

      // Only show error snackbar if not auto-loading
      if (!autoLoadEnabled.value) {
        Get.snackbar(
          'Error',
          'Failed to fetch users from database: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withValues(alpha: 0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
      }
    } finally {
      isLoading.value = false;
      // Disable auto-load after first load to prevent interference with manual searches
      autoLoadEnabled.value = false;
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
      case UserType.driver:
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
      case UserType.driver:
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
