import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../services/search_filter_service.dart';
import '../models/user_type.dart';

/// Mixin to add search and filter functionality to any controller
mixin SearchableMixin on GetxController {
  // Get the search filter service with safe access
  SearchFilterService? _searchService;
  SearchFilterService get searchService {
    _searchService ??= Get.find<SearchFilterService>();
    return _searchService!;
  }

  // Original data list
  final RxList<Map<String, dynamic>> originalData =
      <Map<String, dynamic>>[].obs;

  // Filtered data list
  final RxList<Map<String, dynamic>> filteredData =
      <Map<String, dynamic>>[].obs;

  // User type for filtering
  final Rx<UserType?> userType = Rx<UserType?>(null);

  // Loading state
  final RxBool isFiltering = false.obs;

  /// Initialize searchable functionality
  void initializeSearchable(List<Map<String, dynamic>> data, {UserType? type}) {
    originalData.assignAll(data);
    filteredData.assignAll(data);
    userType.value = type;

    // Setup listeners with a delay to ensure SearchFilterService is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        // Listen to search service changes
        ever(searchService.searchQuery, (_) => _updateFilteredData());
        ever(searchService.activeFilters, (_) => _updateFilteredData());
        ever(searchService.sortBy, (_) => _updateFilteredData());
        ever(searchService.sortAscending, (_) => _updateFilteredData());
      } catch (e) {
        print('Error setting up search service listeners: $e');
        // Retry after a short delay
        Future.delayed(const Duration(milliseconds: 100), () {
          try {
            ever(searchService.searchQuery, (_) => _updateFilteredData());
            ever(searchService.activeFilters, (_) => _updateFilteredData());
            ever(searchService.sortBy, (_) => _updateFilteredData());
            ever(searchService.sortAscending, (_) => _updateFilteredData());
          } catch (retryError) {
            print(
                'Failed to setup search service listeners after retry: $retryError');
          }
        });
      }
    });
  }

  /// Update filtered data when search or filters change
  void _updateFilteredData() {
    isFiltering.value = true;

    try {
      final filtered = searchService.filterData(
        originalData.toList(),
        userType: userType.value,
      );
      filteredData.assignAll(filtered);
    } catch (e) {
      // Handle error gracefully
      filteredData.assignAll(originalData);
    } finally {
      isFiltering.value = false;
    }
  }

  /// Update original data and refresh filters
  void updateData(List<Map<String, dynamic>> newData) {
    originalData.assignAll(newData);
    _updateFilteredData();
  }

  /// Add new item to data
  void addItem(Map<String, dynamic> item) {
    originalData.add(item);
    _updateFilteredData();
  }

  /// Remove item from data
  void removeItem(Map<String, dynamic> item) {
    originalData.remove(item);
    _updateFilteredData();
  }

  /// Update specific item in data
  void updateItem(int index, Map<String, dynamic> updatedItem) {
    if (index >= 0 && index < originalData.length) {
      originalData[index] = updatedItem;
      _updateFilteredData();
    }
  }

  /// Clear all data
  void clearData() {
    originalData.clear();
    filteredData.clear();
  }

  /// Get the current filtered data count
  int get filteredDataCount => filteredData.length;

  /// Get the original data count
  int get originalDataCount => originalData.length;

  /// Check if data is currently filtered
  bool get isDataFiltered =>
      searchService.searchQuery.value.isNotEmpty ||
      searchService.hasActiveFilters;

  /// Get filter summary text
  String get filterSummaryText {
    if (!isDataFiltered) return 'Showing all results';

    final parts = <String>[];

    if (searchService.searchQuery.value.isNotEmpty) {
      parts.add('Search: "${searchService.searchQuery.value}"');
    }

    if (searchService.hasActiveFilters) {
      parts.add('${searchService.activeFilterCount} filter(s) applied');
    }

    return '${parts.join(', ')} • ${filteredDataCount} results';
  }

  /// Apply quick filter (commonly used filters)
  void applyQuickFilter(String filterType, dynamic value) {
    searchService.setFilter(filterType, value);
  }

  /// Clear specific filter
  void clearFilter(String filterType) {
    searchService.removeFilter(filterType);
  }

  /// Toggle sort order
  void toggleSortOrder() {
    searchService.setSortBy(
      searchService.sortBy.value,
      ascending: !searchService.sortAscending.value,
    );
  }

  /// Apply predefined search and filter combinations
  void applySearchPreset(String presetName) {
    switch (presetName) {
      case 'verified_only':
        searchService.setFilter('verified', true);
        break;
      case 'high_rated':
        searchService.setFilter('rating', 4.0);
        searchService.setSortBy('rating', ascending: false);
        break;
      case 'experienced':
        searchService.setFilter('experience', {'min': 5, 'max': 100});
        searchService.setSortBy('experience', ascending: false);
        break;
      case 'recent':
        searchService.setSortBy('name', ascending: true);
        break;
      case 'nearby':
        // This would require location-based filtering
        break;
    }
  }

  /// Get available search presets for current user type
  List<Map<String, String>> getSearchPresets() {
    final basePresets = [
      {'key': 'verified_only', 'label': 'ABTA Verified Only'},
      {'key': 'high_rated', 'label': 'High Rated (4.0+)'},
      {'key': 'experienced', 'label': 'Experienced (5+ years)'},
      {'key': 'recent', 'label': 'Recently Added'},
    ];

    switch (userType.value) {
      case UserType.truckOwner:
        basePresets.addAll([
          {'key': 'heavy_trucks', 'label': 'Heavy Trucks Only'},
          {'key': 'long_distance', 'label': 'Long Distance Drivers'},
        ]);
        break;
      case UserType.fleetOwner:
        basePresets.addAll([
          {'key': 'large_fleet', 'label': 'Large Fleet (50+ vehicles)'},
          {'key': 'established', 'label': 'Established Companies'},
        ]);
        break;
      case UserType.broker:
        basePresets.addAll([
          {'key': 'international', 'label': 'International Freight'},
          {'key': 'specialized', 'label': 'Specialized Services'},
        ]);
        break;
      case UserType.transporter:
        basePresets.addAll([
          {'key': 'door_to_door', 'label': 'Door-to-Door Service'},
          {'key': 'express', 'label': 'Express Delivery'},
        ]);
        break;
      default:
        break;
    }

    return basePresets;
  }

  @override
  void onClose() {
    // Clean up any listeners if needed
    super.onClose();
  }
}
