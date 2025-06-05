import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/unified_search_controller.dart';
import '../../models/user_type.dart';

import '../../widgets/search_filter_widgets.dart';
import '../../widgets/user_database_tile.dart';
import '../../services/search_filter_service.dart';
import '../../services/user_database_service.dart';
import '../../services/test_data_manager.dart';

class UnifiedSearchView extends StatelessWidget {
  const UnifiedSearchView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Ensure SearchFilterService is available first
    if (!Get.isRegistered<SearchFilterService>()) {
      Get.put<SearchFilterService>(SearchFilterService(), permanent: true);
    }

    // Get or create the controller with fallback
    final controller = Get.isRegistered<UnifiedSearchController>()
        ? Get.find<UnifiedSearchController>()
        : Get.put(UnifiedSearchController());

    // Add reactive variable for collapsible filters
    final RxBool isFiltersExpanded = true.obs;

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
      body: Obx(
        () => SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Compact Search Bar
              Container(
                height: 48,
                decoration: BoxDecoration(
                  color: ThemeService.isDarkMode
                      ? Colors.grey[850]
                      : Colors.grey[50],
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: ThemeService.isDarkMode
                        ? Colors.grey[700]!
                        : Colors.grey[300]!,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller.searchController,
                        decoration: InputDecoration(
                          hintText:
                              _getSearchHint(controller.currentUserType.value),
                          hintStyle: TextStyle(
                            color: ThemeService.isDarkMode
                                ? Colors.grey[500]
                                : Colors.grey[600],
                            fontSize: 15,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: ThemeService.isDarkMode
                                ? Colors.grey[400]
                                : Colors.grey[600],
                            size: 20,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        style: TextStyle(
                          color: ThemeService.textColor,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: ThemeService.isDarkMode
                            ? Colors.grey[700]
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: IconButton(
                        onPressed: () => _showAdvancedFilters(
                            context, controller.currentUserType.value),
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          Icons.tune,
                          color: ThemeService.isDarkMode
                              ? Colors.grey[300]
                              : Colors.grey[700],
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Search Result Summary
              Obx(() => SearchResultSummary(
                    totalResults: controller.originalDataCount,
                    filteredResults: controller.filteredDataCount,
                  )),

              const SizedBox(height: 12),

              // Compact User Type Selector
              Container(
                height: 44,
                decoration: BoxDecoration(
                  color: ThemeService.isDarkMode
                      ? Colors.grey[850]
                      : Colors.grey[100],
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: ThemeService.isDarkMode
                        ? Colors.grey[700]!
                        : Colors.grey[300]!,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: UserType.values.map((type) {
                    final isSelected = controller.currentUserType.value == type;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => controller.setUserType(type),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _getUserTypeColor(type)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: _getUserTypeColor(type)
                                          .withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              _getShortUserTypeName(type),
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : ThemeService.isDarkMode
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Show results button for the current user type
              Obx(() => Container(
                    width: double.infinity,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _getUserTypeColor(
                          controller.currentUserType.value ??
                              UserType.truckOwner),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextButton.icon(
                      onPressed: () {
                        // Trigger search for current user type
                        controller.searchUsers();
                      },
                      icon: Icon(
                          _getUserTypeIcon(controller.currentUserType.value ??
                              UserType.truckOwner),
                          color: Colors.white),
                      label: Text(
                        'Show ${controller.currentUserType.value?.displayName ?? 'Users'}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  )),

              const SizedBox(height: 12),

              // Collapsible Quick Access Filters Section
              Obx(() => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: ThemeService.isDarkMode
                            ? Colors.grey[850]
                            : Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: ThemeService.isDarkMode
                              ? Colors.grey[700]!
                              : Colors.grey[200]!,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () => isFiltersExpanded.toggle(),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.tune,
                                  color: ThemeService.isDarkMode
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Quick Filters',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: ThemeService.textColor,
                                  ),
                                ),
                                const Spacer(),
                                if (isFiltersExpanded.value)
                                  TextButton(
                                    onPressed: () => _showAdvancedFilters(
                                        context,
                                        controller.currentUserType.value),
                                    child: const Text('Advanced'),
                                  ),
                                AnimatedRotation(
                                  turns: isFiltersExpanded.value ? 0.5 : 0,
                                  duration: const Duration(milliseconds: 300),
                                  child: Icon(
                                    Icons.keyboard_arrow_up,
                                    color: ThemeService.isDarkMode
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isFiltersExpanded.value) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _buildQuickFilterChips(
                                  controller.currentUserType.value),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )),

              const SizedBox(height: 12),

              // Filter chips - make more compact when filters are collapsed
              Obx(() => FilterChipsRow(
                    userType: controller.currentUserType.value,
                    showSortOption: isFiltersExpanded.value,
                  )),

              const SizedBox(height: 16),

              // Loading state and Results
              if (controller.isLoading.value)
                const SizedBox(
                  height: 200,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (controller.hasSearched.value &&
                  controller.searchResults.isEmpty)
                SizedBox(
                  height: 200,
                  child: Center(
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
                          'No results found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your search or filters',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                        if (!isFiltersExpanded.value) ...[
                          const SizedBox(height: 16),
                          TextButton.icon(
                            onPressed: () => isFiltersExpanded.toggle(),
                            icon: const Icon(Icons.tune),
                            label: const Text('Show Filters'),
                          ),
                        ],
                      ],
                    ),
                  ),
                )
              else if (controller.searchResults.isNotEmpty)
                // Search Results
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.searchResults.length,
                  itemBuilder: (context, index) {
                    final result = controller.searchResults[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: UserDatabaseTile(
                        userData: result,
                        onTap: () => controller.navigateToUserDetails(result),
                      ),
                    );
                  },
                )
              else
                SizedBox(
                  height: 200,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Select search criteria to get started',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (!isFiltersExpanded.value) ...[
                          const SizedBox(height: 16),
                          TextButton.icon(
                            onPressed: () => isFiltersExpanded.toggle(),
                            icon: const Icon(Icons.tune),
                            label: const Text('Show Filters'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

              // Bottom padding
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResultCard(Map<String, dynamic> result) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row with name and verification
            Row(
              children: [
                Expanded(
                  child: Text(
                    result['name'] ?? 'Unknown',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (result['verified'] == true)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified,
                          color: Colors.green,
                          size: 16,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Verified',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // Location
            Row(
              children: [
                const Icon(
                  Icons.location_on,
                  color: Colors.grey,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  result['location'] ?? 'Location not specified',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Rating and Experience
            Row(
              children: [
                // Rating
                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${result['rating'] ?? 0.0}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),

                // Experience
                Row(
                  children: [
                    const Icon(
                      Icons.work,
                      color: Colors.grey,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${result['experience'] ?? 0} years',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Additional info based on user type
            if (result['vehicleType'] != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    FontAwesomeIcons.truck,
                    color: Colors.grey,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    result['vehicleType'],
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],

            if (result['fleetSize'] != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.business,
                    color: Colors.grey,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Fleet Size: ${result['fleetSize']} vehicles',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],

            if (result['specialization'] != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.business_center,
                    color: Colors.grey,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    result['specialization'],
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 12),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // View details action
                      Get.snackbar(
                        'Info',
                        'View details for ${result['name']}',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    },
                    child: const Text('View Details'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Contact action
                      Get.snackbar(
                        'Contact',
                        'Contacting ${result['name']}',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.green.withValues(alpha: 0.8),
                        colorText: Colors.white,
                      );
                    },
                    child: const Text('Contact'),
                  ),
                ),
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

  void _showAdvancedFilters(BuildContext context, UserType? userType) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ThemeService.backgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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

              // Scrollable content area
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Location Filter
                      _buildFilterSection(
                        'Location',
                        Icons.location_on,
                        [
                          'Mumbai',
                          'Delhi',
                          'Bangalore',
                          'Chennai',
                          'Pune',
                          'Kolkata'
                        ],
                      ),

                      // Rating Filter
                      _buildFilterSection(
                        'Rating',
                        Icons.star,
                        ['5 Stars', '4+ Stars', '3+ Stars', 'Any Rating'],
                      ),

                      // Experience Filter
                      _buildFilterSection(
                        'Experience',
                        Icons.work,
                        ['1+ Years', '3+ Years', '5+ Years', '10+ Years'],
                      ),

                      // User type specific filters
                      if (userType != null)
                        ..._buildUserTypeSpecificFilters(userType),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Get.find<SearchFilterService>().clearAllFilters();
                        Get.back();
                      },
                      child: const Text('Clear All'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(),
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Helper method to ensure TestDataManager is available
  TestDataManager _ensureTestDataManager() {
    try {
      return Get.find<TestDataManager>();
    } catch (e) {
      // If not found, initialize it now
      debugPrint('TestDataManager not found, initializing...');
      Get.put(TestDataManager(), permanent: true);
      return Get.find<TestDataManager>();
    }
  }

  void _showTestDataDialog() {
    final testDataManager = _ensureTestDataManager();

    showDialog(
      context: Get.context!,
      builder: (context) => AlertDialog(
        title: const Text('Insert Test Users'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Choose how many test users to create for each type:'),
              const SizedBox(height: 16),

              // Quick options
              ListTile(
                leading: const Icon(Icons.flash_on, color: Colors.green),
                title: const Text('Quick Setup'),
                subtitle: const Text('15 users of each type (45 total)'),
                onTap: () async {
                  Get.back();
                  Get.dialog(
                    const Center(child: CircularProgressIndicator()),
                    barrierDismissible: false,
                  );

                  try {
                    await testDataManager.insertDefaultTestUsers();
                    Get.back(); // Close loading dialog
                    Get.snackbar(
                      'Success',
                      'Test users created successfully!',
                      backgroundColor: Colors.green,
                      colorText: Colors.white,
                    );

                    // Refresh the current view
                    final controller = Get.find<UnifiedSearchController>();
                    controller.searchUsers();
                  } catch (e) {
                    Get.back(); // Close loading dialog
                    Get.snackbar(
                      'Error',
                      'Failed to create test users: $e',
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                    );
                  }
                },
              ),

              const Divider(),

              // Individual type buttons
              ListTile(
                leading: Icon(Icons.business,
                    color: _getUserTypeColor(UserType.fleetOwner)),
                title: const Text('Fleet Owners Only'),
                subtitle: const Text('Create 10 fleet owner test users'),
                onTap: () => _createTestUsersForType(UserType.fleetOwner, 10),
              ),

              ListTile(
                leading: Icon(Icons.badge,
                    color: _getUserTypeColor(UserType.broker)),
                title: const Text('Brokers Only'),
                subtitle: const Text('Create 10 broker test users'),
                onTap: () => _createTestUsersForType(UserType.broker, 10),
              ),

              ListTile(
                leading: Icon(Icons.local_shipping,
                    color: _getUserTypeColor(UserType.transporter)),
                title: const Text('Transporters Only'),
                subtitle: const Text('Create 10 transporter test users'),
                onTap: () => _createTestUsersForType(UserType.transporter, 10),
              ),

              const Divider(),

              // Custom option
              ListTile(
                leading: const Icon(Icons.settings, color: Colors.blue),
                title: const Text('Custom Amount'),
                subtitle: const Text('Choose custom numbers for each type'),
                onTap: () => _showCustomTestDataDialog(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _createTestUsersForType(UserType userType, int count) async {
    final testDataManager = _ensureTestDataManager();

    Get.back(); // Close dialog
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      await testDataManager.insertTestUsersForType(userType, count);
      Get.back(); // Close loading dialog
      Get.snackbar(
        'Success',
        'Created $count ${userType.displayName} test users!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Refresh the current view
      final controller = Get.find<UnifiedSearchController>();
      controller.searchUsers();
    } catch (e) {
      Get.back(); // Close loading dialog
      Get.snackbar(
        'Error',
        'Failed to create ${userType.displayName} test users: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _showCustomTestDataDialog() {
    Get.back(); // Close previous dialog

    final fleetCountController = TextEditingController(text: '10');
    final brokerCountController = TextEditingController(text: '10');
    final transporterCountController = TextEditingController(text: '10');

    showDialog(
      context: Get.context!,
      builder: (context) => AlertDialog(
        title: const Text('Custom Test Data'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: fleetCountController,
              decoration: InputDecoration(
                labelText: 'Fleet Owners',
                prefixIcon: Icon(Icons.business,
                    color: _getUserTypeColor(UserType.fleetOwner)),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: brokerCountController,
              decoration: InputDecoration(
                labelText: 'Brokers',
                prefixIcon: Icon(Icons.badge,
                    color: _getUserTypeColor(UserType.broker)),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: transporterCountController,
              decoration: InputDecoration(
                labelText: 'Transporters',
                prefixIcon: Icon(Icons.local_shipping,
                    color: _getUserTypeColor(UserType.transporter)),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final testDataManager = _ensureTestDataManager();

              final fleetCount = int.tryParse(fleetCountController.text) ?? 0;
              final brokerCount = int.tryParse(brokerCountController.text) ?? 0;
              final transporterCount =
                  int.tryParse(transporterCountController.text) ?? 0;

              if (fleetCount + brokerCount + transporterCount == 0) {
                Get.snackbar('Error', 'Please enter at least one user count');
                return;
              }

              Get.back(); // Close dialog
              Get.dialog(
                const Center(child: CircularProgressIndicator()),
                barrierDismissible: false,
              );

              try {
                await testDataManager.insertCustomTestUsers(
                  fleetOwners: fleetCount,
                  brokers: brokerCount,
                  transporters: transporterCount,
                );

                Get.back(); // Close loading dialog
                Get.snackbar(
                  'Success',
                  'Created ${fleetCount + brokerCount + transporterCount} test users!',
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );

                // Refresh the current view
                final controller = Get.find<UnifiedSearchController>();
                controller.searchUsers();
              } catch (e) {
                Get.back(); // Close loading dialog
                Get.snackbar(
                  'Error',
                  'Failed to create custom test users: $e',
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(
      String title, IconData icon, List<String> options) {
    final filterService = Get.find<SearchFilterService>();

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
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: ThemeService.onSurfaceColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: options.map((option) {
            return Obx(() {
              final isSelected =
                  filterService.activeFilters[title.toLowerCase()] == option;
              return FilterChip(
                label: Text(option, style: const TextStyle(fontSize: 12)),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    filterService.setFilter(title.toLowerCase(), option);
                  } else {
                    filterService.removeFilter(title.toLowerCase());
                  }
                },
                selectedColor: ThemeService.primaryColor.withValues(alpha: 0.2),
                checkmarkColor: ThemeService.primaryColor,
              );
            });
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  List<Widget> _buildUserTypeSpecificFilters(UserType userType) {
    switch (userType) {
      case UserType.truckOwner:
        return [
          _buildFilterSection(
            'Vehicle Type',
            FontAwesomeIcons.truck,
            [
              'Heavy Truck',
              'Medium Truck',
              'Light Truck',
              'Container',
              'Trailer'
            ],
          ),
        ];
      case UserType.fleetOwner:
        return [
          _buildFilterSection(
            'Fleet Size',
            Icons.business,
            ['1-5 Vehicles', '6-15 Vehicles', '16-50 Vehicles', '50+ Vehicles'],
          ),
        ];
      case UserType.broker:
        return [
          _buildFilterSection(
            'Specialization',
            Icons.business_center,
            [
              'International',
              'Domestic',
              'Heavy Machinery',
              'Perishables',
              'Chemicals'
            ],
          ),
        ];
      case UserType.transporter:
        return [
          _buildFilterSection(
            'Service Type',
            Icons.local_shipping,
            [
              'Door-to-Door',
              'Warehouse to Warehouse',
              'Express Delivery',
              'Bulk Transport'
            ],
          ),
        ];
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

  List<Widget> _buildQuickFilterChips(UserType? userType) {
    if (userType == null) return [];

    final filterService = Get.find<SearchFilterService>();

    List<Map<String, dynamic>> filters = [];

    switch (userType) {
      case UserType.truckOwner:
        filters = [
          {'key': 'location', 'label': 'Mumbai', 'value': 'Mumbai'},
          {'key': 'location', 'label': 'Delhi', 'value': 'Delhi'},
          {
            'key': 'vehicleType',
            'label': 'Heavy Truck',
            'value': 'Heavy Truck'
          },
          {
            'key': 'experience',
            'label': '5+ Years',
            'value': {'min': 5, 'max': 100}
          },
          {'key': 'rating', 'label': '4+ Rating', 'value': 4.0},
          {'key': 'verified', 'label': 'Verified', 'value': true},
        ];
        break;
      case UserType.fleetOwner:
        filters = [
          {'key': 'location', 'label': 'Mumbai', 'value': 'Mumbai'},
          {'key': 'location', 'label': 'Bangalore', 'value': 'Bangalore'},
          {
            'key': 'fleetSize',
            'label': '10+ Vehicles',
            'value': {'min': 10, 'max': 1000}
          },
          {
            'key': 'experience',
            'label': '5+ Years',
            'value': {'min': 5, 'max': 100}
          },
          {'key': 'rating', 'label': '4+ Rating', 'value': 4.0},
          {'key': 'verified', 'label': 'Verified', 'value': true},
        ];
        break;
      case UserType.broker:
        filters = [
          {'key': 'location', 'label': 'Mumbai', 'value': 'Mumbai'},
          {'key': 'location', 'label': 'Chennai', 'value': 'Chennai'},
          {
            'key': 'specialization',
            'label': 'International',
            'value': 'International Freight'
          },
          {
            'key': 'experience',
            'label': '3+ Years',
            'value': {'min': 3, 'max': 100}
          },
          {'key': 'rating', 'label': '4+ Rating', 'value': 4.0},
          {'key': 'verified', 'label': 'Verified', 'value': true},
        ];
        break;
      case UserType.transporter:
        filters = [
          {'key': 'location', 'label': 'Mumbai', 'value': 'Mumbai'},
          {'key': 'location', 'label': 'Pune', 'value': 'Pune'},
          {
            'key': 'serviceType',
            'label': 'Door-to-Door',
            'value': 'Door-to-Door'
          },
          {
            'key': 'experience',
            'label': '5+ Years',
            'value': {'min': 5, 'max': 100}
          },
          {'key': 'rating', 'label': '4+ Rating', 'value': 4.0},
          {'key': 'verified', 'label': 'Verified', 'value': true},
        ];
        break;
    }

    return filters.map((filter) {
      return Obx(() {
        final filterKey = filter['key'] as String;
        final filterValue = filter['value'];
        final isActive = filterService.activeFilters.containsKey(filterKey);

        return FilterChip(
          label: Text(
            filter['label']!,
            style: TextStyle(
              fontSize: 12,
              color: isActive
                  ? Colors.white
                  : ThemeService.isDarkMode
                      ? Colors.grey[300]
                      : Colors.grey[700],
            ),
          ),
          selected: isActive,
          onSelected: (selected) {
            if (selected) {
              filterService.setFilter(filterKey, filterValue);
            } else {
              filterService.removeFilter(filterKey);
            }
          },
          backgroundColor:
              ThemeService.isDarkMode ? Colors.grey[800] : Colors.grey[200],
          selectedColor: _getUserTypeColor(userType),
          checkmarkColor: Colors.white,
          side: BorderSide(
            color: isActive ? _getUserTypeColor(userType) : Colors.transparent,
            width: 1,
          ),
        );
      });
    }).toList();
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
