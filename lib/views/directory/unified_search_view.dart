import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/unified_search_controller.dart';
import '../../models/user_type.dart';

import '../../widgets/search_filter_widgets.dart';
import '../../widgets/user_database_tile.dart';
import '../../services/search_filter_service.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(
              '${'search'.tr} ${controller.currentUserType.value?.displayName ?? 'search_users'.tr}',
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

              // Quick Filter Chips for Cities and Vehicle Types
              Obx(() =>
                  _buildQuickFilterSection(controller.currentUserType.value)),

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
                          controller.currentUserType.value ?? UserType.driver),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextButton.icon(
                      onPressed: controller.isLoading.value
                          ? null
                          : () {
                              // Trigger search for current user type
                              controller.searchUsers();
                            },
                      icon: controller.isLoading.value
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Icon(
                              _getUserTypeIcon(
                                  controller.currentUserType.value ??
                                      UserType.driver),
                              color: Colors.white),
                      label: Text(
                        controller.isLoading.value
                            ? 'Loading ${controller.currentUserType.value?.displayName ?? 'Users'}...'
                            : controller.hasSearched.value
                                ? 'Refresh ${controller.currentUserType.value?.displayName ?? 'Users'}'
                                : 'Show ${controller.currentUserType.value?.displayName ?? 'Users'}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  )),

              const SizedBox(height: 16),

              // Loading state and Results
              if (controller.isLoading.value)
                Container(
                  height: 200,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          strokeWidth: 3,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Loading ${controller.currentUserType.value?.displayName ?? 'users'}...',
                          style: TextStyle(
                            fontSize: 16,
                            color: ThemeService.textColor.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (controller.hasSearched.value &&
                  controller.searchResults.isEmpty)
                Container(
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
                Container(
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
                          'Click the button above to start searching',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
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
                    child: Text('view_details'.tr),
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
                    child: Text('contact'.tr),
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
      case UserType.driver:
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
      case UserType.driver:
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
                      child: Text('clear_all'.tr),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(),
                      child: Text('apply'.tr),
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
        title: Text('insert_test_users'.tr),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('choose_test_users_count'.tr),
              const SizedBox(height: 16),

              // Quick options
              ListTile(
                leading: const Icon(Icons.flash_on, color: Colors.green),
                title: Text('quick_setup'.tr),
                subtitle: Text('users_each_type'.tr),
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
                title: Text('fleet_owners_only'.tr),
                subtitle: Text('create_fleet_owner_users'.tr),
                onTap: () => _createTestUsersForType(UserType.fleetOwner, 10),
              ),

              ListTile(
                leading: Icon(Icons.badge,
                    color: _getUserTypeColor(UserType.broker)),
                title: Text('brokers_only'.tr),
                subtitle: Text('create_broker_users'.tr),
                onTap: () => _createTestUsersForType(UserType.broker, 10),
              ),

              ListTile(
                leading: Icon(Icons.local_shipping,
                    color: _getUserTypeColor(UserType.transporter)),
                title: Text('transporters_only'.tr),
                subtitle: Text('create_transporter_users'.tr),
                onTap: () => _createTestUsersForType(UserType.transporter, 10),
              ),

              const Divider(),

              // Custom option
              ListTile(
                leading: const Icon(Icons.settings, color: Colors.blue),
                title: Text('custom_amount'.tr),
                subtitle: Text('choose_custom_numbers'.tr),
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
        title: Text('custom_test_data'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: fleetCountController,
              decoration: InputDecoration(
                labelText: 'fleet_owners'.tr,
                prefixIcon: Icon(Icons.business,
                    color: _getUserTypeColor(UserType.fleetOwner)),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: brokerCountController,
              decoration: InputDecoration(
                labelText: 'brokers'.tr,
                prefixIcon: Icon(Icons.badge,
                    color: _getUserTypeColor(UserType.broker)),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: transporterCountController,
              decoration: InputDecoration(
                labelText: 'transporters'.tr,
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
            child: Text('create'.tr),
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
      case UserType.driver:
        return [
          _buildFilterSection(
            'Vehicle Type',
            FontAwesomeIcons.truck,
            [
              '17 Feet Open',
              '20 Feet Open',
              '22 Feet Open',
              '24 Feet Open',
              '32 Feet Single Axle',
              '32 Feet Multi Axle',
              '40ft Trailer',
              'Trala - 30MT',
              'Container',
              'Tipper',
              'Tanker'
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
      case UserType.driver:
        return const Color(0xFFEA580C);
      case UserType.fleetOwner:
        return const Color(0xFF2563EB);
      case UserType.broker:
        return const Color(0xFF0D9488);
      case UserType.transporter:
        return const Color(0xFF7C3AED);
    }
  }

  IconData _getUserTypeIcon(UserType userType) {
    switch (userType) {
      case UserType.driver:
        return Icons.engineering;
      case UserType.fleetOwner:
        return Icons.business;
      case UserType.broker:
        return Icons.badge;
      case UserType.transporter:
        return Icons.local_shipping;
    }
  }

  /// Build quick filter section with cities and vehicle types
  Widget _buildQuickFilterSection(UserType? userType) {
    if (userType == null) return const SizedBox.shrink();

    final filterService = Get.find<SearchFilterService>();

    // Define city filters
    final cityFilters = [
      {'key': 'location', 'label': 'Mumbai', 'value': 'Mumbai'},
      {'key': 'location', 'label': 'Delhi', 'value': 'Delhi'},
      {'key': 'location', 'label': 'Bangalore', 'value': 'Bangalore'},
      {'key': 'location', 'label': 'Chennai', 'value': 'Chennai'},
      {'key': 'location', 'label': 'Pune', 'value': 'Pune'},
      {'key': 'location', 'label': 'Kolkata', 'value': 'Kolkata'},
    ];

    // Define user type specific filters
    List<Map<String, dynamic>> specificFilters = [];
    switch (userType) {
      case UserType.driver:
        specificFilters = [
          {
            'key': 'vehicleType',
            'label': '20 Feet Open',
            'value': '20 Feet Open'
          },
          {
            'key': 'vehicleType',
            'label': '24 Feet Open',
            'value': '24 Feet Open'
          },
          {
            'key': 'vehicleType',
            'label': '32 Feet Single Axle',
            'value': '32 Feet Single Axle'
          },
          {'key': 'vehicleType', 'label': 'Container', 'value': 'Container'},
          {
            'key': 'vehicleType',
            'label': '40ft Trailer',
            'value': '40ft Trailer'
          },
          {
            'key': 'vehicleType',
            'label': 'Trala - 30MT',
            'value': 'Trala - 30MT'
          },
        ];
        break;
      case UserType.fleetOwner:
        specificFilters = [
          {
            'key': 'fleetSize',
            'label': '10+ Vehicles',
            'value': {'min': 10, 'max': 1000}
          },
          {
            'key': 'fleetSize',
            'label': '50+ Vehicles',
            'value': {'min': 50, 'max': 1000}
          },
          {
            'key': 'vehicleType',
            'label': 'Large Fleet',
            'value': '32 Feet Multi Axle'
          },
          {
            'key': 'vehicleType',
            'label': 'Mixed Fleet',
            'value': 'Mixed Fleet'
          },
        ];
        break;
      case UserType.broker:
        specificFilters = [
          {
            'key': 'specialization',
            'label': 'International',
            'value': 'International Freight'
          },
          {
            'key': 'specialization',
            'label': 'Domestic',
            'value': 'Domestic Cargo'
          },
          {
            'key': 'specialization',
            'label': 'Heavy Machinery',
            'value': 'Heavy Machinery'
          },
          {
            'key': 'specialization',
            'label': 'Perishables',
            'value': 'Perishables'
          },
        ];
        break;
      case UserType.transporter:
        specificFilters = [
          {
            'key': 'serviceType',
            'label': 'Door-to-Door',
            'value': 'Door-to-Door'
          },
          {
            'key': 'serviceType',
            'label': 'Warehouse',
            'value': 'Warehouse to Warehouse'
          },
          {
            'key': 'serviceType',
            'label': 'Express',
            'value': 'Express Delivery'
          },
          {
            'key': 'serviceType',
            'label': 'Bulk Transport',
            'value': 'Bulk Transport'
          },
        ];
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cities section
          if (cityFilters.isNotEmpty) ...[
            Row(
              children: [
                Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  'Popular Cities',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: ThemeService.textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: cityFilters
                  .map((filter) =>
                      _buildFilterChip(filter, userType, filterService))
                  .toList(),
            ),
            const SizedBox(height: 16),
          ],

          // User type specific filters section
          if (specificFilters.isNotEmpty) ...[
            Row(
              children: [
                Icon(_getFilterIcon(userType),
                    size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  _getFilterSectionTitle(userType),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: ThemeService.textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: specificFilters
                  .map((filter) =>
                      _buildFilterChip(filter, userType, filterService))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  /// Build individual filter chip
  Widget _buildFilterChip(Map<String, dynamic> filter, UserType? userType,
      SearchFilterService filterService) {
    return Obx(() {
      final filterKey = filter['key'] as String;
      final filterValue = filter['value'];
      final isActive = filterService.activeFilters.containsKey(filterKey) &&
          filterService.activeFilters[filterKey] == filterValue;

      return FilterChip(
        label: Text(
          filter['label']!,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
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
            ThemeService.isDarkMode ? Colors.grey[800] : Colors.grey[100],
        selectedColor: _getUserTypeColor(userType ?? UserType.driver),
        checkmarkColor: Colors.white,
        side: BorderSide(
          color: isActive
              ? _getUserTypeColor(userType ?? UserType.driver)
              : ThemeService.isDarkMode
                  ? Colors.grey[600]!
                  : Colors.grey[300]!,
          width: 1,
        ),
        elevation: isActive ? 2 : 0,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      );
    });
  }

  /// Get icon for filter section based on user type
  IconData _getFilterIcon(UserType? userType) {
    switch (userType) {
      case UserType.driver:
        return FontAwesomeIcons.truck;
      case UserType.fleetOwner:
        return Icons.business;
      case UserType.broker:
        return Icons.business_center;
      case UserType.transporter:
        return Icons.local_shipping;
      default:
        return Icons.filter_list;
    }
  }

  /// Get filter section title based on user type
  String _getFilterSectionTitle(UserType? userType) {
    switch (userType) {
      case UserType.driver:
        return 'Vehicle Types';
      case UserType.fleetOwner:
        return 'Fleet & Vehicles';
      case UserType.broker:
        return 'Specializations';
      case UserType.transporter:
        return 'Service Types';
      default:
        return 'Quick Filters';
    }
  }

  List<Map<String, dynamic>> _getFiltersForUserType(UserType userType) {
    switch (userType) {
      case UserType.driver:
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
