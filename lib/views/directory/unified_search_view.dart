import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/unified_search_controller.dart';
import '../../models/user_type.dart';

class UnifiedSearchView extends StatelessWidget {
  const UnifiedSearchView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UnifiedSearchController());

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(
              'Search ${controller.currentUserType.value?.displayName ?? 'Users'}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            )),
        backgroundColor: ThemeService.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: ThemeService.textColor),
          onPressed: () => Get.back(),
        ),
      ),
      backgroundColor: ThemeService.backgroundColor,
      body: Obx(() => Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: ThemeService.dividerColor),
                    borderRadius: BorderRadius.circular(50),
                    color: ThemeService.cardColor,
                  ),
                  child: TextField(
                    controller: controller.searchController,
                    decoration: InputDecoration(
                      hintText:
                          _getSearchHint(controller.currentUserType.value),
                      prefixIcon: Icon(
                        Icons.search,
                        color: ThemeService.isDarkMode
                            ? Colors.grey[400]
                            : Colors.grey[600],
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                      hintStyle: TextStyle(
                        color: ThemeService.isDarkMode
                            ? Colors.grey[400]
                            : Colors.grey[600],
                      ),
                    ),
                    style: TextStyle(color: ThemeService.textColor),
                    onChanged: controller.updateSearchQuery,
                  ),
                ),
                const SizedBox(height: 20),

                // User Type Selector
                Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: ThemeService.cardColor,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: ThemeService.dividerColor),
                  ),
                  child: Row(
                    children: UserType.values.map((type) {
                      final isSelected =
                          controller.currentUserType.value == type;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => controller.setUserType(type),
                          child: Container(
                            margin: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? _getUserTypeColor(type).withOpacity(0.2)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(20),
                              border: isSelected
                                  ? Border.all(color: _getUserTypeColor(type))
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                _getShortUserTypeName(type),
                                style: TextStyle(
                                  color: isSelected
                                      ? _getUserTypeColor(type)
                                      : ThemeService.textColor.withOpacity(0.7),
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // Filter Options
                _buildFilterSection(controller),

                const SizedBox(height: 20),

                // Show Results Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.searchUsers,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _getUserTypeColor(
                          controller.currentUserType.value ??
                              UserType.truckOwner),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                    child: controller.isLoading.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            'Show ${controller.currentUserType.value?.displayName ?? 'Results'}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                // Results Section
                Expanded(
                  child: _buildResultsSection(controller),
                ),
              ],
            ),
          )),
    );
  }

  Widget _buildFilterSection(UnifiedSearchController controller) {
    final userType = controller.currentUserType.value ?? UserType.truckOwner;
    final filters = _getFiltersForUserType(userType);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Filters',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: ThemeService.textColor,
          ),
        ),
        const SizedBox(height: 12),

        // First row of filters
        SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: filters
                .take(3)
                .map((filter) =>
                    _buildFilterChip(filter['icon'], filter['label']))
                .toList(),
          ),
        ),

        if (filters.length > 3) ...[
          const SizedBox(height: 10),
          // Second row of filters
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: filters
                  .skip(3)
                  .take(3)
                  .map((filter) =>
                      _buildFilterChip(filter['icon'], filter['label']))
                  .toList(),
            ),
          ),
        ],

        const SizedBox(height: 10),
        // ABTA Verified filter (always available)
        SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 10,
            children: [
              _buildFilterChip(Icons.check_circle, 'ABTA Verified',
                  isWide: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(IconData icon, String label,
      {bool isWide = false, double? iconSize}) {
    return Container(
      width: isWide ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: ThemeService.dividerColor),
        borderRadius: BorderRadius.circular(25),
        color: ThemeService.cardColor,
      ),
      child: Row(
        mainAxisSize: isWide ? MainAxisSize.max : MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: iconSize ?? 18,
            color:
                ThemeService.isDarkMode ? Colors.grey[400] : Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: ThemeService.textColor,
              fontSize: 14,
            ),
          ),
          if (isWide) const Spacer(),
          if (isWide)
            Icon(
              Icons.keyboard_arrow_down,
              color:
                  ThemeService.isDarkMode ? Colors.grey[400] : Colors.grey[600],
            ),
        ],
      ),
    );
  }

  Widget _buildResultsSection(UnifiedSearchController controller) {
    if (controller.isLoading.value) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (controller.searchResults.isEmpty && controller.hasSearched.value) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No ${controller.currentUserType.value?.displayName.toLowerCase() ?? 'results'} found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search criteria',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    if (controller.searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getUserTypeIcon(
                  controller.currentUserType.value ?? UserType.truckOwner),
              size: 64,
              color: _getUserTypeColor(
                      controller.currentUserType.value ?? UserType.truckOwner)
                  .withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Search for ${controller.currentUserType.value?.displayName ?? 'Users'}',
              style: TextStyle(
                fontSize: 18,
                color: ThemeService.textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Use the search bar and filters above',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: controller.searchResults.length,
      itemBuilder: (context, index) {
        final result = controller.searchResults[index];
        return _buildResultCard(
            result, controller.currentUserType.value ?? UserType.truckOwner);
      },
    );
  }

  Widget _buildResultCard(Map<String, dynamic> result, UserType userType) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: ThemeService.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: ThemeService.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getUserTypeColor(userType).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getUserTypeIcon(userType),
                    color: _getUserTypeColor(userType),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result['name'] ?? 'Unknown',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: ThemeService.textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        result['location'] ?? 'Location not specified',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                if (result['verified'] == true)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified,
                          color: Colors.green,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'ABTA',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (result['rating'] != null) ...[
                  Icon(Icons.star, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    result['rating'].toString(),
                    style: TextStyle(
                      fontSize: 14,
                      color: ThemeService.textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
                if (result['experience'] != null) ...[
                  Icon(Icons.work, color: Colors.grey[600], size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${result['experience']} years',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getSearchHint(UserType? userType) {
    switch (userType) {
      case UserType.truckOwner:
        return 'Search for driver by name, city, route...';
      case UserType.fleetOwner:
        return 'Search for fleet owner by name, city, route...';
      case UserType.broker:
        return 'Search for broker by name, city, route...';
      case UserType.transporter:
        return 'Search for transporter by name, city, route...';
      default:
        return 'Search by name, city, route...';
    }
  }

  String _getShortUserTypeName(UserType userType) {
    switch (userType) {
      case UserType.truckOwner:
        return 'Drivers';
      case UserType.fleetOwner:
        return 'Fleet';
      case UserType.broker:
        return 'Brokers';
      case UserType.transporter:
        return 'Transport';
    }
  }

  Color _getUserTypeColor(UserType userType) {
    switch (userType) {
      case UserType.truckOwner:
        return Colors.orange;
      case UserType.fleetOwner:
        return Colors.blue;
      case UserType.broker:
        return Colors.teal;
      case UserType.transporter:
        return Colors.amber;
    }
  }

  IconData _getUserTypeIcon(UserType userType) {
    switch (userType) {
      case UserType.truckOwner:
        return Icons.engineering;
      case UserType.fleetOwner:
        return Icons.business;
      case UserType.broker:
        return Icons.badge;
      case UserType.transporter:
        return Icons.local_shipping;
    }
  }

  List<Map<String, dynamic>> _getFiltersForUserType(UserType userType) {
    switch (userType) {
      case UserType.truckOwner:
        return [
          {'icon': Icons.location_on, 'label': 'Location'},
          {'icon': FontAwesomeIcons.truck, 'label': 'Vehicle Type'},
          {'icon': Icons.route, 'label': 'Routes'},
          {'icon': Icons.star, 'label': 'Rating'},
          {'icon': Icons.language, 'label': 'Language'},
          {'icon': Icons.access_time, 'label': 'Experience'},
        ];
      case UserType.fleetOwner:
        return [
          {'icon': Icons.location_on, 'label': 'Location'},
          {'icon': FontAwesomeIcons.truck, 'label': 'Fleet Size'},
          {'icon': Icons.route, 'label': 'Routes'},
          {'icon': Icons.star, 'label': 'Rating'},
          {'icon': Icons.language, 'label': 'Language'},
          {'icon': Icons.access_time, 'label': 'Experience'},
        ];
      case UserType.broker:
        return [
          {'icon': Icons.location_on, 'label': 'Location'},
          {'icon': FontAwesomeIcons.truck, 'label': 'Vehicle Type'},
          {'icon': Icons.route, 'label': 'Routes'},
          {'icon': Icons.star, 'label': 'Rating'},
          {'icon': Icons.language, 'label': 'Language'},
          {'icon': Icons.access_time, 'label': 'Experience'},
        ];
      case UserType.transporter:
        return [
          {'icon': Icons.location_on, 'label': 'Location'},
          {'icon': Icons.local_shipping, 'label': 'Vehicle Type'},
          {'icon': Icons.route, 'label': 'Routes'},
          {'icon': Icons.star, 'label': 'Rating'},
          {'icon': Icons.language, 'label': 'Language'},
          {'icon': Icons.access_time, 'label': 'Experience'},
        ];
    }
  }
}
