import 'dart:math';
import 'package:get/get.dart';
import '../models/user_type.dart';

/// Comprehensive search and filter service for all tiles
class SearchFilterService extends GetxService {
  static SearchFilterService get to => Get.find();

  // Search query
  final RxString searchQuery = ''.obs;

  // Filter states
  final RxMap<String, dynamic> activeFilters = <String, dynamic>{}.obs;
  final RxBool isAdvancedSearchEnabled = false.obs;

  // Sort options
  final RxString sortBy = 'relevance'.obs;
  final RxBool sortAscending = true.obs;

  // Search history
  final RxList<String> searchHistory = <String>[].obs;
  final int maxHistoryItems = 10;

  /// Initialize the service
  @override
  void onInit() {
    super.onInit();
    _loadSearchHistory();
  }

  /// Set search query
  void setSearchQuery(String query) {
    searchQuery.value = query.trim();
    if (query.isNotEmpty && !searchHistory.contains(query)) {
      _addToSearchHistory(query);
    }
  }

  /// Clear search query
  void clearSearchQuery() {
    searchQuery.value = '';
  }

  /// Set filter
  void setFilter(String key, dynamic value) {
    if (value == null ||
        (value is String && value.isEmpty) ||
        (value is List && value.isEmpty)) {
      activeFilters.remove(key);
    } else {
      activeFilters[key] = value;
    }
  }

  /// Remove filter
  void removeFilter(String key) {
    activeFilters.remove(key);
  }

  /// Clear all filters
  void clearAllFilters() {
    activeFilters.clear();
  }

  /// Toggle advanced search
  void toggleAdvancedSearch() {
    isAdvancedSearchEnabled.value = !isAdvancedSearchEnabled.value;
  }

  /// Set sort option
  void setSortBy(String sortOption, {bool ascending = true}) {
    sortBy.value = sortOption;
    sortAscending.value = ascending;
  }

  /// Check if any filters are active
  bool get hasActiveFilters => activeFilters.isNotEmpty;

  /// Get filter count
  int get activeFilterCount => activeFilters.length;

  /// Filter data based on search query and filters
  List<Map<String, dynamic>> filterData(List<Map<String, dynamic>> data,
      {UserType? userType}) {
    List<Map<String, dynamic>> filteredData = List.from(data);

    // FIRST: Apply user type filter to ensure only relevant results
    if (userType != null) {
      filteredData = _filterByUserType(filteredData, userType);
    }

    // Apply text search
    if (searchQuery.value.isNotEmpty) {
      filteredData = _applyTextSearch(filteredData);
    }

    // Apply filters
    if (hasActiveFilters) {
      filteredData = _applyFilters(filteredData, userType);
    }

    // Apply sorting
    filteredData = _applySorting(filteredData);

    return filteredData;
  }

  /// Apply text search to data
  List<Map<String, dynamic>> _applyTextSearch(List<Map<String, dynamic>> data) {
    final query = searchQuery.value.toLowerCase();

    return data.where((item) {
      // Search in common fields
      final searchableFields = [
        'name',
        'location',
        'city',
        'company',
        'phone',
        'email',
        'vehicleType',
        'truckType',
        'routes',
        'preferredRoutes',
        'specialization',
        'serviceType',
        'transportType'
      ];

      for (String field in searchableFields) {
        final value = item[field];
        if (value != null) {
          String stringValue = value.toString().toLowerCase();
          if (stringValue.contains(query)) {
            return true;
          }
        }
      }

      // Search in array fields
      final arrayFields = [
        'vehicleTypes',
        'routes',
        'operatingRoutes',
        'languages'
      ];
      for (String field in arrayFields) {
        final value = item[field];
        if (value is List) {
          for (var arrayItem in value) {
            if (arrayItem.toString().toLowerCase().contains(query)) {
              return true;
            }
          }
        }
      }

      return false;
    }).toList();
  }

  /// Apply filters to data
  List<Map<String, dynamic>> _applyFilters(
      List<Map<String, dynamic>> data, UserType? userType) {
    List<Map<String, dynamic>> filteredData = List.from(data);

    activeFilters.forEach((filterKey, filterValue) {
      switch (filterKey) {
        case 'location':
          filteredData = _filterByLocation(filteredData, filterValue);
          break;
        case 'rating':
          filteredData = _filterByRating(filteredData, filterValue);
          break;
        case 'experience':
          filteredData = _filterByExperience(filteredData, filterValue);
          break;
        case 'verified':
          filteredData = _filterByVerification(filteredData, filterValue);
          break;
        case 'vehicleType':
          filteredData = _filterByVehicleType(filteredData, filterValue);
          break;
        case 'fleetSize':
          filteredData = _filterByFleetSize(filteredData, filterValue);
          break;
        case 'language':
          filteredData = _filterByLanguage(filteredData, filterValue);
          break;
        case 'routes':
          filteredData = _filterByRoutes(filteredData, filterValue);
          break;
        case 'availability':
          filteredData = _filterByAvailability(filteredData, filterValue);
          break;
        case 'priceRange':
          filteredData = _filterByPriceRange(filteredData, filterValue);
          break;
        case 'specialization':
          filteredData = _filterBySpecialization(filteredData, filterValue);
          break;
        case 'serviceType':
          filteredData = _filterByServiceType(filteredData, filterValue);
          break;
        case 'transportType':
          filteredData = _filterByTransportType(filteredData, filterValue);
          break;
        case 'fromCity':
          filteredData = _filterByFromCity(filteredData, filterValue);
          break;
        case 'toCity':
          filteredData = _filterByToCity(filteredData, filterValue);
          break;
        case 'truckTypes':
          filteredData = _filterByTruckTypes(filteredData, filterValue);
          break;
        case 'aadharNumber':
          filteredData = _filterByAadharNumber(filteredData, filterValue);
          break;
        case 'drivingLicenseNumber':
          filteredData =
              _filterByDrivingLicenseNumber(filteredData, filterValue);
          break;
        case 'customTruckType':
          filteredData = _filterByCustomTruckType(filteredData, filterValue);
          break;
      }
    });

    return filteredData;
  }

  /// Filter by location
  List<Map<String, dynamic>> _filterByLocation(
      List<Map<String, dynamic>> data, dynamic locationFilter) {
    if (locationFilter is String && locationFilter.isNotEmpty) {
      return data.where((item) {
        final location = item['location']?.toString() ?? '';
        final city = item['city']?.toString() ?? '';
        final address = item['address']?.toString() ?? '';

        return location.toLowerCase().contains(locationFilter.toLowerCase()) ||
            city.toLowerCase().contains(locationFilter.toLowerCase()) ||
            address.toLowerCase().contains(locationFilter.toLowerCase());
      }).toList();
    }
    return data;
  }

  /// Filter by rating
  List<Map<String, dynamic>> _filterByRating(
      List<Map<String, dynamic>> data, dynamic ratingFilter) {
    if (ratingFilter is double || ratingFilter is int) {
      final minRating = ratingFilter.toDouble();
      return data.where((item) {
        final rating = item['rating'];
        if (rating is num) {
          return rating.toDouble() >= minRating;
        }
        return false;
      }).toList();
    }
    return data;
  }

  /// Filter by experience
  List<Map<String, dynamic>> _filterByExperience(
      List<Map<String, dynamic>> data, dynamic experienceFilter) {
    if (experienceFilter is Map) {
      final minExp = experienceFilter['min'] as int? ?? 0;
      final maxExp = experienceFilter['max'] as int? ?? 100;

      return data.where((item) {
        final experience = item['experience'] ?? item['yearsOfExperience'];
        if (experience is num) {
          final exp = experience.toInt();
          return exp >= minExp && exp <= maxExp;
        }
        return false;
      }).toList();
    }
    return data;
  }

  /// Filter by verification status
  List<Map<String, dynamic>> _filterByVerification(
      List<Map<String, dynamic>> data, bool isVerified) {
    return data.where((item) {
      return item['verified'] == isVerified;
    }).toList();
  }

  /// Filter by user type to ensure only relevant results are shown
  List<Map<String, dynamic>> _filterByUserType(
      List<Map<String, dynamic>> data, UserType userType) {
    final filtered = data.where((item) {
      final itemUserType = item['userType']?.toString() ?? '';
      final itemUserTypeDisplay = item['userTypeDisplay']?.toString() ?? '';

      // Check for multiple roles (new format) - try both enum formats
      final itemUserRoles = item['userRoles'];
      if (itemUserRoles is List) {
        // Check if any of the user's roles match the search type
        for (var role in itemUserRoles) {
          final roleString = role.toString();
          // Match both "UserType.fleetOwner" and "fleetOwner" formats
          if (roleString == userType.toString() ||
              roleString == userType.name) {
            return true;
          }
        }
      }

      // Match by primary userType enum string (backward compatibility)
      if (itemUserType == userType.toString() ||
          itemUserType == userType.name) {
        return true;
      }

      // Match by display name as fallback
      if (itemUserTypeDisplay == userType.displayName) {
        return true;
      }

      return false;
    }).toList();

    // Debug logging
    print('SearchFilterService: Filtering for ${userType.displayName}');
    print(
        '  Looking for roles: "${userType.toString()}" or "${userType.name}"');
    print('Input data count: ${data.length}');
    print('Filtered data count: ${filtered.length}');

    // Debug: Show some sample user roles for troubleshooting
    if (filtered.length == 0 && data.isNotEmpty) {
      print('Sample user roles from data:');
      for (int i = 0; i < min(3, data.length); i++) {
        final sampleUser = data[i];
        print('  User ${sampleUser['name']}: ${sampleUser['userRoles']}');
      }
    }

    return filtered;
  }

  /// Filter by vehicle type
  List<Map<String, dynamic>> _filterByVehicleType(
      List<Map<String, dynamic>> data, dynamic vehicleTypeFilter) {
    if (vehicleTypeFilter is String && vehicleTypeFilter.isNotEmpty) {
      return data.where((item) {
        final vehicleType = item['vehicleType']?.toString() ?? '';
        final truckType = item['truckType']?.toString() ?? '';
        final vehicleTypes = item['vehicleTypes'];

        if (vehicleType
                .toLowerCase()
                .contains(vehicleTypeFilter.toLowerCase()) ||
            truckType.toLowerCase().contains(vehicleTypeFilter.toLowerCase())) {
          return true;
        }

        if (vehicleTypes is List) {
          return vehicleTypes.any((type) => type
              .toString()
              .toLowerCase()
              .contains(vehicleTypeFilter.toLowerCase()));
        }

        return false;
      }).toList();
    }
    return data;
  }

  /// Filter by fleet size
  List<Map<String, dynamic>> _filterByFleetSize(
      List<Map<String, dynamic>> data, dynamic fleetSizeFilter) {
    if (fleetSizeFilter is Map) {
      final minSize = fleetSizeFilter['min'] as int? ?? 0;
      final maxSize = fleetSizeFilter['max'] as int? ?? 1000;

      return data.where((item) {
        final fleetSize = item['fleetSize'] ??
            item['totalVehicles'] ??
            item['numberOfVehicles'] ??
            item['vehicleCount'];

        if (fleetSize is num) {
          final size = fleetSize.toInt();
          return size >= minSize && size <= maxSize;
        }

        // Handle string representations
        if (fleetSize is String) {
          final sizeInt = int.tryParse(fleetSize);
          if (sizeInt != null) {
            return sizeInt >= minSize && sizeInt <= maxSize;
          }
        }

        return false;
      }).toList();
    }
    return data;
  }

  /// Filter by language
  List<Map<String, dynamic>> _filterByLanguage(
      List<Map<String, dynamic>> data, String language) {
    if (language.isNotEmpty) {
      return data.where((item) {
        final languages = item['languagesSpoken']?.toString() ?? '';
        final languageList = item['languages'];

        if (languages.toLowerCase().contains(language.toLowerCase())) {
          return true;
        }

        if (languageList is List) {
          return languageList.any((lang) =>
              lang.toString().toLowerCase().contains(language.toLowerCase()));
        }

        return false;
      }).toList();
    }
    return data;
  }

  /// Filter by routes
  List<Map<String, dynamic>> _filterByRoutes(
      List<Map<String, dynamic>> data, String route) {
    if (route.isNotEmpty) {
      return data.where((item) {
        final routes = item['routes']?.toString() ?? '';
        final preferredRoutes = item['preferredRoutes']?.toString() ?? '';
        final operatingRoutes = item['operatingRoutes'];

        if (routes.toLowerCase().contains(route.toLowerCase()) ||
            preferredRoutes.toLowerCase().contains(route.toLowerCase())) {
          return true;
        }

        if (operatingRoutes is List) {
          return operatingRoutes.any(
              (r) => r.toString().toLowerCase().contains(route.toLowerCase()));
        }

        return false;
      }).toList();
    }
    return data;
  }

  /// Filter by availability
  List<Map<String, dynamic>> _filterByAvailability(
      List<Map<String, dynamic>> data, bool isAvailable) {
    return data.where((item) {
      return item['available'] == isAvailable ||
          item['isAvailable'] == isAvailable;
    }).toList();
  }

  /// Filter by price range
  List<Map<String, dynamic>> _filterByPriceRange(
      List<Map<String, dynamic>> data, Map<String, dynamic> priceRange) {
    final minPrice = priceRange['min'] as double? ?? 0.0;
    final maxPrice = priceRange['max'] as double? ?? double.infinity;

    return data.where((item) {
      final price = item['price'] ?? item['rate'] ?? item['cost'];
      if (price is num) {
        final priceValue = price.toDouble();
        return priceValue >= minPrice && priceValue <= maxPrice;
      }
      return false;
    }).toList();
  }

  /// Filter by specialization
  List<Map<String, dynamic>> _filterBySpecialization(
      List<Map<String, dynamic>> data, String specialization) {
    if (specialization.isNotEmpty) {
      return data.where((item) {
        final itemSpecialization = item['specialization']?.toString() ?? '';
        final businessType = item['businessType']?.toString() ?? '';
        final serviceSpecialty = item['serviceSpecialty']?.toString() ?? '';
        final services = item['services'];

        if (itemSpecialization
                .toLowerCase()
                .contains(specialization.toLowerCase()) ||
            businessType.toLowerCase().contains(specialization.toLowerCase()) ||
            serviceSpecialty
                .toLowerCase()
                .contains(specialization.toLowerCase())) {
          return true;
        }

        // Check in services array
        if (services is List) {
          return services.any((service) => service
              .toString()
              .toLowerCase()
              .contains(specialization.toLowerCase()));
        }

        return false;
      }).toList();
    }
    return data;
  }

  /// Filter by service type
  List<Map<String, dynamic>> _filterByServiceType(
      List<Map<String, dynamic>> data, String serviceType) {
    if (serviceType.isNotEmpty) {
      return data.where((item) {
        final itemServiceType = item['serviceType']?.toString() ?? '';
        final transportType = item['transportType']?.toString() ?? '';
        final deliveryType = item['deliveryType']?.toString() ?? '';
        final services = item['services'];

        if (itemServiceType.toLowerCase().contains(serviceType.toLowerCase()) ||
            transportType.toLowerCase().contains(serviceType.toLowerCase()) ||
            deliveryType.toLowerCase().contains(serviceType.toLowerCase())) {
          return true;
        }

        // Check in services array
        if (services is List) {
          return services.any((service) => service
              .toString()
              .toLowerCase()
              .contains(serviceType.toLowerCase()));
        }

        return false;
      }).toList();
    }
    return data;
  }

  /// Filter by transport type
  List<Map<String, dynamic>> _filterByTransportType(
      List<Map<String, dynamic>> data, dynamic transportTypeFilter) {
    if (transportTypeFilter is String && transportTypeFilter.isNotEmpty) {
      return data.where((item) {
        final transportType = item['transportType']?.toString() ?? '';
        final vehicleCapacity = item['vehicleCapacity']?.toString() ?? '';

        return transportType
                .toLowerCase()
                .contains(transportTypeFilter.toLowerCase()) ||
            vehicleCapacity
                .toLowerCase()
                .contains(transportTypeFilter.toLowerCase());
      }).toList();
    }
    return data;
  }

  /// Apply sorting to data
  List<Map<String, dynamic>> _applySorting(List<Map<String, dynamic>> data) {
    List<Map<String, dynamic>> sortedData = List.from(data);

    switch (sortBy.value) {
      case 'name':
        sortedData.sort((a, b) {
          final nameA = a['name']?.toString() ?? '';
          final nameB = b['name']?.toString() ?? '';
          return sortAscending.value
              ? nameA.compareTo(nameB)
              : nameB.compareTo(nameA);
        });
        break;
      case 'rating':
        sortedData.sort((a, b) {
          final ratingA = a['rating'] as num? ?? 0;
          final ratingB = b['rating'] as num? ?? 0;
          return sortAscending.value
              ? ratingA.compareTo(ratingB)
              : ratingB.compareTo(ratingA);
        });
        break;
      case 'experience':
        sortedData.sort((a, b) {
          final expA = (a['experience'] ?? a['yearsOfExperience']) as num? ?? 0;
          final expB = (b['experience'] ?? b['yearsOfExperience']) as num? ?? 0;
          return sortAscending.value
              ? expA.compareTo(expB)
              : expB.compareTo(expA);
        });
        break;
      case 'location':
        sortedData.sort((a, b) {
          final locA = a['location']?.toString() ?? '';
          final locB = b['location']?.toString() ?? '';
          return sortAscending.value
              ? locA.compareTo(locB)
              : locB.compareTo(locA);
        });
        break;
      case 'verified':
        sortedData.sort((a, b) {
          final verifiedA = a['verified'] as bool? ?? false;
          final verifiedB = b['verified'] as bool? ?? false;
          if (sortAscending.value) {
            return verifiedA == verifiedB ? 0 : (verifiedA ? -1 : 1);
          } else {
            return verifiedA == verifiedB ? 0 : (verifiedA ? 1 : -1);
          }
        });
        break;
      case 'relevance':
      default:
        // Keep original order for relevance
        break;
    }

    return sortedData;
  }

  /// Add to search history
  void _addToSearchHistory(String query) {
    searchHistory.remove(query); // Remove if already exists
    searchHistory.insert(0, query); // Add to beginning

    // Limit history size
    if (searchHistory.length > maxHistoryItems) {
      searchHistory.removeRange(maxHistoryItems, searchHistory.length);
    }

    _saveSearchHistory();
  }

  /// Load search history from storage
  void _loadSearchHistory() {
    // TODO: Implement persistent storage
    // For now, just initialize with empty list
  }

  /// Save search history to storage
  void _saveSearchHistory() {
    // TODO: Implement persistent storage
  }

  /// Get available filter options for user type
  Map<String, List<String>> getFilterOptions(UserType userType) {
    switch (userType) {
      case UserType.driver:
        return {
          'vehicleType': [
            'Heavy Truck',
            'Medium Truck',
            'Light Truck',
            'Tipper',
            'Container'
          ],
          'location': [
            'Mumbai',
            'Delhi',
            'Bangalore',
            'Chennai',
            'Kolkata',
            'Pune',
            'Ahmedabad'
          ],
          'language': [
            'Hindi',
            'English',
            'Tamil',
            'Telugu',
            'Marathi',
            'Gujarati',
            'Bengali'
          ],
        };
      case UserType.fleetOwner:
        return {
          'fleetSizeRange': ['1-10', '11-25', '26-50', '51-100', '100+'],
          'location': [
            'Mumbai',
            'Delhi',
            'Bangalore',
            'Chennai',
            'Kolkata',
            'Pune',
            'Ahmedabad'
          ],
          'vehicleType': [
            'Heavy Truck',
            'Medium Truck',
            'Light Truck',
            'Mixed Fleet'
          ],
        };
      case UserType.broker:
        return {
          'specialization': [
            'International Freight',
            'Domestic Cargo',
            'Heavy Machinery',
            'Perishables'
          ],
          'location': [
            'Mumbai',
            'Delhi',
            'Bangalore',
            'Chennai',
            'Kolkata',
            'Pune',
            'Ahmedabad'
          ],
          'experienceRange': ['0-2', '3-5', '6-10', '11-15', '15+'],
        };
      case UserType.transporter:
        return {
          'serviceType': [
            'Door-to-Door',
            'Warehouse to Warehouse',
            'Express Delivery',
            'Bulk Transport'
          ],
          'location': [
            'Mumbai',
            'Delhi',
            'Bangalore',
            'Chennai',
            'Kolkata',
            'Pune',
            'Ahmedabad'
          ],
          'transportType': [
            'General Transport',
            'Cold Chain',
            'Hazardous Materials',
            'Oversized Cargo'
          ],
        };
    }
  }

  /// Get sort options
  List<Map<String, String>> get sortOptions => [
        {'key': 'relevance', 'label': 'Relevance'},
        {'key': 'name', 'label': 'Name'},
        {'key': 'rating', 'label': 'Rating'},
        {'key': 'experience', 'label': 'Experience'},
        {'key': 'location', 'label': 'Location'},
        {'key': 'verified', 'label': 'Verification Status'},
      ];

  /// Reset all search and filter settings
  void reset() {
    clearSearchQuery();
    clearAllFilters();
    sortBy.value = 'relevance';
    sortAscending.value = true;
    isAdvancedSearchEnabled.value = false;
  }

  /// Get search suggestions based on history and popular searches
  List<String> getSearchSuggestions(String query) {
    final suggestions = <String>[];

    // Add from search history
    for (String historyItem in searchHistory) {
      if (historyItem.toLowerCase().contains(query.toLowerCase())) {
        suggestions.add(historyItem);
      }
    }

    // Add popular searches (mock data)
    final popularSearches = [
      'Mumbai to Delhi',
      'Heavy truck driver',
      'Fleet owner',
      'Transport broker',
      'Container truck',
      'Experienced driver'
    ];

    for (String popular in popularSearches) {
      if (popular.toLowerCase().contains(query.toLowerCase()) &&
          !suggestions.contains(popular)) {
        suggestions.add(popular);
      }
    }

    return suggestions.take(5).toList();
  }

  /// Filter by from city
  List<Map<String, dynamic>> _filterByFromCity(
      List<Map<String, dynamic>> data, dynamic fromCityFilter) {
    if (fromCityFilter is String && fromCityFilter.isNotEmpty) {
      return data.where((item) {
        final location = item['location']?.toString() ?? '';
        final city = item['city']?.toString() ?? '';
        final address = item['address']?.toString() ?? '';

        return _matchesCityOrPincode(
                location.toLowerCase(), fromCityFilter.toLowerCase()) ||
            _matchesCityOrPincode(
                city.toLowerCase(), fromCityFilter.toLowerCase()) ||
            _matchesCityOrPincode(
                address.toLowerCase(), fromCityFilter.toLowerCase());
      }).toList();
    }
    return data;
  }

  /// Filter by to city
  List<Map<String, dynamic>> _filterByToCity(
      List<Map<String, dynamic>> data, dynamic toCityFilter) {
    if (toCityFilter is String && toCityFilter.isNotEmpty) {
      return data.where((item) {
        final location = item['location']?.toString() ?? '';
        final city = item['city']?.toString() ?? '';
        final operatingRoutes = item['operatingRoutes'] as List?;
        final operatingAreas = item['operatingAreas'] as List?;
        final serviceAreas = item['serviceAreas'] as List?;
        final branchOffices = item['branchOffices'] as List?;

        // Check location and city
        if (_matchesCityOrPincode(
                location.toLowerCase(), toCityFilter.toLowerCase()) ||
            _matchesCityOrPincode(
                city.toLowerCase(), toCityFilter.toLowerCase())) {
          return true;
        }

        // Check operating routes
        if (operatingRoutes != null) {
          for (final route in operatingRoutes) {
            if (_matchesCityOrPincode(
                route.toString().toLowerCase(), toCityFilter.toLowerCase())) {
              return true;
            }
          }
        }

        // Check operating areas
        if (operatingAreas != null) {
          for (final area in operatingAreas) {
            if (_matchesCityOrPincode(
                area.toString().toLowerCase(), toCityFilter.toLowerCase())) {
              return true;
            }
          }
        }

        // Check service areas
        if (serviceAreas != null) {
          for (final area in serviceAreas) {
            if (_matchesCityOrPincode(
                area.toString().toLowerCase(), toCityFilter.toLowerCase())) {
              return true;
            }
          }
        }

        // Check branch offices
        if (branchOffices != null) {
          for (final office in branchOffices) {
            if (_matchesCityOrPincode(
                office.toString().toLowerCase(), toCityFilter.toLowerCase())) {
              return true;
            }
          }
        }

        return false;
      }).toList();
    }
    return data;
  }

  /// Filter by truck types (multiple selection)
  List<Map<String, dynamic>> _filterByTruckTypes(
      List<Map<String, dynamic>> data, dynamic truckTypesFilter) {
    if (truckTypesFilter is List<String> && truckTypesFilter.isNotEmpty) {
      return data.where((item) {
        final vehicleType = item['vehicleType']?.toString() ?? '';
        final truckType = item['truckType']?.toString() ?? '';
        final vehicleTypes = item['vehicleTypes'] as List?;
        final truckTypePreference = item['truckTypePreference'] as List?;
        final vehicleTypesOwned = item['vehicleTypesOwned'] as List?;
        final vehicleTypesHandled = item['vehicleTypesHandled'] as List?;

        // Check if any selected truck type matches
        for (final selectedType in truckTypesFilter) {
          if (selectedType == 'Other')
            continue; // Skip 'Other' as it's handled separately

          // Check single vehicle/truck type
          if (vehicleType.toLowerCase().contains(selectedType.toLowerCase()) ||
              truckType.toLowerCase().contains(selectedType.toLowerCase())) {
            return true;
          }

          // Check vehicle types list
          if (vehicleTypes != null) {
            for (final type in vehicleTypes) {
              if (type
                  .toString()
                  .toLowerCase()
                  .contains(selectedType.toLowerCase())) {
                return true;
              }
            }
          }

          // Check truck type preference
          if (truckTypePreference != null) {
            for (final type in truckTypePreference) {
              if (type
                  .toString()
                  .toLowerCase()
                  .contains(selectedType.toLowerCase())) {
                return true;
              }
            }
          }

          // Check vehicle types owned
          if (vehicleTypesOwned != null) {
            for (final type in vehicleTypesOwned) {
              if (type
                  .toString()
                  .toLowerCase()
                  .contains(selectedType.toLowerCase())) {
                return true;
              }
            }
          }

          // Check vehicle types handled
          if (vehicleTypesHandled != null) {
            for (final type in vehicleTypesHandled) {
              if (type
                  .toString()
                  .toLowerCase()
                  .contains(selectedType.toLowerCase())) {
                return true;
              }
            }
          }
        }

        return false;
      }).toList();
    }
    return data;
  }

  /// Filter by custom truck type (when "Other" is selected)
  List<Map<String, dynamic>> _filterByCustomTruckType(
      List<Map<String, dynamic>> data, dynamic customTruckTypeFilter) {
    if (customTruckTypeFilter is String && customTruckTypeFilter.isNotEmpty) {
      // Only apply if 'Other' is selected in truckTypes
      final selectedTruckTypes = activeFilters['truckTypes'] as List<String>?;
      if (selectedTruckTypes != null && selectedTruckTypes.contains('Other')) {
        return data.where((item) {
          final vehicleType = item['vehicleType']?.toString() ?? '';
          final truckType = item['truckType']?.toString() ?? '';
          final vehicleTypes = item['vehicleTypes'] as List?;
          final truckTypePreference = item['truckTypePreference'] as List?;

          // Check if custom type matches any vehicle type
          if (vehicleType
                  .toLowerCase()
                  .contains(customTruckTypeFilter.toLowerCase()) ||
              truckType
                  .toLowerCase()
                  .contains(customTruckTypeFilter.toLowerCase())) {
            return true;
          }

          // Check vehicle types list
          if (vehicleTypes != null) {
            for (final type in vehicleTypes) {
              if (type
                  .toString()
                  .toLowerCase()
                  .contains(customTruckTypeFilter.toLowerCase())) {
                return true;
              }
            }
          }

          // Check truck type preference
          if (truckTypePreference != null) {
            for (final type in truckTypePreference) {
              if (type
                  .toString()
                  .toLowerCase()
                  .contains(customTruckTypeFilter.toLowerCase())) {
                return true;
              }
            }
          }

          return false;
        }).toList();
      }
    }
    return data;
  }

  /// Filter by Aadhar number (exact match for drivers)
  List<Map<String, dynamic>> _filterByAadharNumber(
      List<Map<String, dynamic>> data, dynamic aadharFilter) {
    if (aadharFilter is String && aadharFilter.isNotEmpty) {
      return data.where((item) {
        final aadharNumber = item['aadharNumber']?.toString() ?? '';
        final documentId = item['documentId']?.toString() ?? '';
        final idNumber = item['idNumber']?.toString() ?? '';

        // Check if the entered Aadhar number matches
        return aadharNumber == aadharFilter ||
            documentId == aadharFilter ||
            idNumber == aadharFilter ||
            // Also check if it's a partial match for progressive search
            aadharNumber.contains(aadharFilter) ||
            documentId.contains(aadharFilter) ||
            idNumber.contains(aadharFilter);
      }).toList();
    }
    return data;
  }

  /// Filter by driving license number (exact match for drivers)
  List<Map<String, dynamic>> _filterByDrivingLicenseNumber(
      List<Map<String, dynamic>> data, dynamic licenseFilter) {
    if (licenseFilter is String && licenseFilter.isNotEmpty) {
      return data.where((item) {
        final licenseNumber = item['licenseNumber']?.toString() ?? '';
        final drivingLicense = item['drivingLicense']?.toString() ?? '';
        final dlNumber = item['dlNumber']?.toString() ?? '';
        final licenseId = item['licenseId']?.toString() ?? '';

        // Check if the entered license number matches
        return licenseNumber == licenseFilter ||
            drivingLicense == licenseFilter ||
            dlNumber == licenseFilter ||
            licenseId == licenseFilter ||
            // Also check if it's a partial match for progressive search
            licenseNumber.contains(licenseFilter) ||
            drivingLicense.contains(licenseFilter) ||
            dlNumber.contains(licenseFilter) ||
            licenseId.contains(licenseFilter);
      }).toList();
    }
    return data;
  }

  /// Helper method to match city names or pincodes
  bool _matchesCityOrPincode(String itemLocation, String searchTerm) {
    if (itemLocation.isEmpty || searchTerm.isEmpty) return false;

    // Remove common separators and normalize
    final normalizedItem =
        itemLocation.replaceAll(RegExp(r'[,\-\s]+'), ' ').toLowerCase();
    final normalizedSearch =
        searchTerm.replaceAll(RegExp(r'[,\-\s]+'), ' ').toLowerCase();

    // Check if the search term contains numbers (likely pincode)
    final hasNumbers = RegExp(r'\d').hasMatch(normalizedSearch);

    if (hasNumbers) {
      // Extract numbers from both strings for pincode matching
      final itemNumbers = RegExp(r'\d+')
          .allMatches(normalizedItem)
          .map((match) => match.group(0)!)
          .join(' ');
      final searchNumbers = RegExp(r'\d+')
          .allMatches(normalizedSearch)
          .map((match) => match.group(0)!)
          .join(' ');

      // Check if any number in search matches item numbers
      return itemNumbers.contains(searchNumbers) ||
          normalizedItem.contains(normalizedSearch);
    } else {
      // Text-based matching
      return normalizedItem.contains(normalizedSearch);
    }
  }
}
