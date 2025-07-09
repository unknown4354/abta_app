import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../services/search_filter_service.dart';
import '../controllers/theme_service.dart';
import '../models/user_type.dart';

/// Compact search bar widget that can be placed above any tile list
class CompactSearchBar extends StatelessWidget {
  final String? hintText;
  final VoidCallback? onFilterTap;
  final bool showFilterButton;
  final EdgeInsets? padding;

  const CompactSearchBar({
    Key? key,
    this.hintText,
    this.onFilterTap,
    this.showFilterButton = true,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final searchService = Get.find<SearchFilterService>();

    return Container(
      padding:
          padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: ThemeService.cardColor,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: ThemeService.dividerColor),
              ),
              child: TextField(
                onChanged: searchService.setSearchQuery,
                decoration: InputDecoration(
                  hintText: hintText ?? 'Search...',
                  prefixIcon: Icon(
                    Icons.search,
                    color: ThemeService.onSurfaceVariant,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  hintStyle: TextStyle(
                    color: ThemeService.onSurfaceVariant,
                  ),
                ),
                style: TextStyle(color: ThemeService.onSurfaceColor),
              ),
            ),
          ),
          if (showFilterButton) ...[
            const SizedBox(width: 12),
            Obx(() => IconButton(
                  onPressed: onFilterTap,
                  icon: Stack(
                    children: [
                      Icon(
                        Icons.filter_list,
                        color: searchService.hasActiveFilters
                            ? ThemeService.primaryColor
                            : ThemeService.onSurfaceVariant,
                      ),
                      if (searchService.hasActiveFilters)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: ThemeService.primaryColor,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '${searchService.activeFilterCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                )),
          ],
        ],
      ),
    );
  }
}

/// Horizontal filter chips that can be placed below search bar
class FilterChipsRow extends StatelessWidget {
  final UserType? userType;
  final bool showSortOption;
  final EdgeInsets? padding;

  const FilterChipsRow({
    Key? key,
    this.userType,
    this.showSortOption = true,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final searchService = Get.find<SearchFilterService>();

    return Container(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick filter chips
          Obx(() {
            final quickFilters = _getQuickFilters();
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: quickFilters.map((filter) {
                final isActive =
                    searchService.activeFilters.containsKey(filter['key']);
                return FilterChip(
                  label: Text(filter['label']),
                  selected: isActive,
                  onSelected: (selected) {
                    if (selected) {
                      searchService.setFilter(filter['key'], filter['value']);
                    } else {
                      searchService.removeFilter(filter['key']);
                    }
                  },
                  selectedColor:
                      ThemeService.primaryColor.withValues(alpha: 0.2),
                  checkmarkColor: ThemeService.primaryColor,
                );
              }).toList(),
            );
          }),

          // Sort option
          if (showSortOption) ...[
            const SizedBox(height: 8),
            Obx(() => Row(
                  children: [
                    Icon(
                      Icons.sort,
                      size: 16,
                      color: ThemeService.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: searchService.sortBy.value,
                      items: searchService.sortOptions.map((option) {
                        return DropdownMenuItem<String>(
                          value: option['key'],
                          child: Text(option['label']!),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          searchService.setSortBy(value);
                        }
                      },
                      underline: Container(),
                      style: TextStyle(
                        color: ThemeService.onSurfaceColor,
                        fontSize: 14,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        searchService.setSortBy(
                          searchService.sortBy.value,
                          ascending: !searchService.sortAscending.value,
                        );
                      },
                      icon: Icon(
                        searchService.sortAscending.value
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 16,
                        color: ThemeService.onSurfaceVariant,
                      ),
                    ),
                  ],
                )),
          ],
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getQuickFilters() {
    final baseFilters = [
      {'key': 'verified', 'label': 'ABTA Verified', 'value': true},
      {'key': 'rating', 'label': 'High Rated', 'value': 4.0},
    ];

    switch (userType) {
      case UserType.driver:
        baseFilters.addAll([
          {
            'key': 'vehicleType',
            'label': 'Heavy Truck',
            'value': 'Heavy Truck'
          },
          {
            'key': 'experience',
            'label': 'Experienced',
            'value': {'min': 5, 'max': 100}
          },
        ]);
        break;
      case UserType.fleetOwner:
        baseFilters.addAll([
          {
            'key': 'fleetSize',
            'label': 'Large Fleet',
            'value': {'min': 50, 'max': 1000}
          },
        ]);
        break;
      case UserType.broker:
        baseFilters.addAll([
          {
            'key': 'specialization',
            'label': 'International',
            'value': 'International Freight'
          },
        ]);
        break;
      case UserType.transporter:
        baseFilters.addAll([
          {
            'key': 'serviceType',
            'label': 'Door-to-Door',
            'value': 'Door-to-Door'
          },
        ]);
        break;
      default:
        break;
    }

    return baseFilters;
  }
}

/// Search result summary widget
class SearchResultSummary extends StatelessWidget {
  final int totalResults;
  final int filteredResults;
  final EdgeInsets? padding;

  const SearchResultSummary({
    Key? key,
    required this.totalResults,
    required this.filteredResults,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final searchService = Get.find<SearchFilterService>();

    return Obx(() {
      // Always show total results, even when no filters applied
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.2), width: 1),
        ),
        child: Row(
          children: [
            // Results count icon
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: ThemeService.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.search,
                color: ThemeService.primaryColor,
                size: 16,
              ),
            ),
            const SizedBox(width: 12),

            // Results text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _buildResultsText(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  if (_buildFilterText().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      _buildFilterText(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Clear filters button
            if (searchService.hasActiveFilters ||
                searchService.searchQuery.value.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: Colors.red.withOpacity(0.3), width: 1),
                ),
                child: InkWell(
                  onTap: () => searchService.reset(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.clear,
                        color: Colors.red[600],
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Clear',
                        style: TextStyle(
                          color: Colors.red[600],
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  String _buildResultsText() {
    if (filteredResults != totalResults) {
      return 'Showing $filteredResults of $totalResults results';
    } else {
      return '$totalResults results found';
    }
  }

  String _buildFilterText() {
    final searchService = Get.find<SearchFilterService>();
    final parts = <String>[];

    if (searchService.searchQuery.value.isNotEmpty) {
      parts.add('Search: "${searchService.searchQuery.value}"');
    }

    if (searchService.hasActiveFilters) {
      parts.add('${searchService.activeFilterCount} filter(s) active');
    }

    return parts.join(' • ');
  }
}

/// Advanced filter bottom sheet
class AdvancedFilterSheet extends StatelessWidget {
  final UserType? userType;

  const AdvancedFilterSheet({
    Key? key,
    this.userType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final searchService = Get.find<SearchFilterService>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ThemeService.backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Text(
                  'Advanced Filters',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ThemeService.onSurfaceColor,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Get.back(),
                icon: Icon(Icons.close, color: ThemeService.onSurfaceColor),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Filter sections based on user type
          ...(_buildFilterSections()),

          const SizedBox(height: 24),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    searchService.clearAllFilters();
                    Get.back();
                  },
                  child: Text('Clear All'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  child: Text('Apply Filters'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFilterSections() {
    final searchService = Get.find<SearchFilterService>();
    final filterOptions = userType != null
        ? searchService.getFilterOptions(userType!)
        : <String, List<String>>{};

    final sections = <Widget>[];

    // Location filter
    if (filterOptions.containsKey('location')) {
      sections.add(_buildDropdownFilter(
        'Location',
        'location',
        filterOptions['location']!,
        Icons.location_on,
      ));
      sections.add(const SizedBox(height: 16));
    }

    // Rating filter
    sections.add(_buildRatingFilter());
    sections.add(const SizedBox(height: 16));

    // Experience filter
    sections.add(_buildRangeFilter(
      'Years of Experience',
      'experience',
      0,
      30,
      Icons.work,
    ));
    sections.add(const SizedBox(height: 16));

    // Vehicle type filter (for relevant user types)
    if (filterOptions.containsKey('vehicleType')) {
      sections.add(_buildDropdownFilter(
        'Vehicle Type',
        'vehicleType',
        filterOptions['vehicleType']!,
        FontAwesomeIcons.truck,
      ));
      sections.add(const SizedBox(height: 16));
    }

    return sections;
  }

  Widget _buildDropdownFilter(
    String title,
    String filterKey,
    List<String> options,
    IconData icon,
  ) {
    final searchService = Get.find<SearchFilterService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: ThemeService.onSurfaceVariant),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: ThemeService.onSurfaceColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Obx(() => DropdownButtonFormField<String>(
              value: searchService.activeFilters[filterKey] as String?,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              items: [
                DropdownMenuItem<String>(
                  value: null,
                  child: Text('Any'),
                ),
                ...options.map((option) => DropdownMenuItem<String>(
                      value: option,
                      child: Text(option),
                    )),
              ],
              onChanged: (value) {
                searchService.setFilter(filterKey, value);
              },
            )),
      ],
    );
  }

  Widget _buildRatingFilter() {
    final searchService = Get.find<SearchFilterService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.star, size: 16, color: Colors.amber),
            const SizedBox(width: 8),
            Text(
              'Minimum Rating',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: ThemeService.onSurfaceColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Obx(() {
          final currentRating =
              searchService.activeFilters['rating'] as double? ?? 0.0;
          return Slider(
            value: currentRating,
            min: 0.0,
            max: 5.0,
            divisions: 10,
            label: currentRating == 0.0
                ? 'Any'
                : '${currentRating.toStringAsFixed(1)}+',
            onChanged: (value) {
              searchService.setFilter('rating', value == 0.0 ? null : value);
            },
          );
        }),
      ],
    );
  }

  Widget _buildRangeFilter(
    String title,
    String filterKey,
    int min,
    int max,
    IconData icon,
  ) {
    final searchService = Get.find<SearchFilterService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: ThemeService.onSurfaceVariant),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: ThemeService.onSurfaceColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Obx(() {
          final filterValue =
              searchService.activeFilters[filterKey] as Map<String, int>?;
          final currentMin = filterValue?['min']?.toDouble() ?? min.toDouble();
          final currentMax = filterValue?['max']?.toDouble() ?? max.toDouble();

          return RangeSlider(
            values: RangeValues(currentMin, currentMax),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            labels: RangeLabels(
              currentMin.toInt().toString(),
              currentMax.toInt().toString(),
            ),
            onChanged: (values) {
              searchService.setFilter(filterKey, {
                'min': values.start.toInt(),
                'max': values.end.toInt(),
              });
            },
          );
        }),
      ],
    );
  }

  static void show(BuildContext context, {UserType? userType}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => AdvancedFilterSheet(userType: userType),
    );
  }
}

/// Search suggestions dropdown
class SearchSuggestions extends StatelessWidget {
  final String query;
  final Function(String) onSuggestionSelected;

  const SearchSuggestions({
    Key? key,
    required this.query,
    required this.onSuggestionSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) return const SizedBox.shrink();

    final searchService = Get.find<SearchFilterService>();
    final suggestions = searchService.getSearchSuggestions(query);

    if (suggestions.isEmpty) return const SizedBox.shrink();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: suggestions.map((suggestion) {
          return ListTile(
            leading: Icon(
              Icons.search,
              color: ThemeService.onSurfaceVariant,
              size: 20,
            ),
            title: Text(suggestion),
            onTap: () => onSuggestionSelected(suggestion),
          );
        }).toList(),
      ),
    );
  }
}
