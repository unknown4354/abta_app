import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/unified_search_controller.dart';
import '../../models/user_type.dart';
import '../../utils/responsive_utils.dart';

import '../../widgets/search_filter_widgets.dart';
import '../../widgets/user_database_tile.dart';
import '../../widgets/route_truck_filter_widget.dart';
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
        title: LayoutBuilder(
          builder: (context, constraints) {
            return Obx(
              () => Text(
                controller.currentUserType.value?.displayName ??
                    'Search users...',
                style: context.responsiveTextStyle(
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            );
          },
        ),
        backgroundColor: ThemeService.cardColor,
        elevation: 0,
        toolbarHeight: ResponsiveUtils.getResponsiveButtonHeight(
          Get.context!,
          mobile: 56,
          tablet: 60,
          desktop: 64,
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: ThemeService.textColor),
          onPressed: () => Get.back(),
        ),
      ),
      backgroundColor: ThemeService.backgroundColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Obx(
            () => SingleChildScrollView(
              padding: context.responsivePadding(),
              child: Column(
                children: [
                  // Compact Search Bar
                  Container(
                    height: context.responsiveButtonHeight(
                      mobile: 48,
                      tablet: 52,
                      desktop: 56,
                    ),
                    decoration: BoxDecoration(
                      color: ThemeService.isDarkMode
                          ? Colors.grey[850]
                          : Colors.grey[50],
                      borderRadius: context.responsiveBorderRadius(
                        mobile: 24,
                        tablet: 26,
                        desktop: 28,
                      ),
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
                              hintText: _getSearchHint(
                                controller.currentUserType.value,
                              ),
                              hintStyle: context.responsiveTextStyle(
                                TextStyle(
                                  color: ThemeService.isDarkMode
                                      ? Colors.grey[500]
                                      : Colors.grey[600],
                                  fontSize: 15,
                                ),
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: ThemeService.isDarkMode
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                                size: context.responsiveIconSize(20),
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: context.responsiveSpacing(),
                                vertical: context.responsiveSpacing(
                                  mobile: 12,
                                  tablet: 14,
                                  desktop: 16,
                                ),
                              ),
                            ),
                            style: context.responsiveTextStyle(
                              TextStyle(
                                color: ThemeService.textColor,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(
                            right: context.responsiveSpacing(
                              mobile: 4,
                              tablet: 6,
                              desktop: 8,
                            ),
                          ),
                          width: context.responsiveIconSize(36),
                          height: context.responsiveIconSize(36),
                          decoration: BoxDecoration(
                            color: ThemeService.isDarkMode
                                ? Colors.grey[700]
                                : Colors.grey[300],
                            borderRadius: BorderRadius.circular(
                              context.responsiveIconSize(18),
                            ),
                          ),
                          child: IconButton(
                            onPressed: () => _showAdvancedFilters(
                              context,
                              controller.currentUserType.value,
                            ),
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              Icons.tune,
                              color: ThemeService.isDarkMode
                                  ? Colors.grey[300]
                                  : Colors.grey[700],
                              size: context.responsiveIconSize(18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Search Result Summary
                  Obx(
                    () => SearchResultSummary(
                      totalResults: controller.originalDataCount,
                      filteredResults: controller.filteredDataCount,
                    ),
                  ),

                  SizedBox(height: context.responsiveSpacing()),

                  // Route and Truck Type Filters
                  Obx(
                    () => RouteTruckFilterWidget(
                      userType: controller.currentUserType.value,
                      onFiltersChanged: (filters) {
                        // The widget handles its own filter updates
                        // This callback can be used for additional logic if needed
                      },
                    ),
                  ),

                  SizedBox(height: context.responsiveSpacing()),

                  // Compact User Type Selector
                  Container(
                    height: context.responsiveButtonHeight(
                      mobile: 44,
                      tablet: 48,
                      desktop: 52,
                    ),
                    decoration: BoxDecoration(
                      color: ThemeService.isDarkMode
                          ? Colors.grey[850]
                          : Colors.grey[100],
                      borderRadius: context.responsiveBorderRadius(
                        mobile: 22,
                        tablet: 24,
                        desktop: 26,
                      ),
                      border: Border.all(
                        color: ThemeService.isDarkMode
                            ? Colors.grey[700]!
                            : Colors.grey[300]!,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: UserType.values.map((type) {
                        final isSelected =
                            controller.currentUserType.value == type;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => controller.setUserType(type),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: EdgeInsets.all(
                                context.responsiveSpacing(
                                  mobile: 3,
                                  tablet: 4,
                                  desktop: 5,
                                ),
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? _getUserTypeColor(type)
                                    : Colors.transparent,
                                borderRadius: context.responsiveBorderRadius(
                                  mobile: 20,
                                  tablet: 22,
                                  desktop: 24,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: _getUserTypeColor(
                                            type,
                                          ).withValues(alpha: 0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Center(
                                child: Text(
                                  _getShortUserTypeName(type),
                                  style: context.responsiveTextStyle(
                                    TextStyle(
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
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  SizedBox(height: context.responsiveSpacing()),

                  // Show results button for the current user type
                  Obx(
                    () => Container(
                      width: double.infinity,
                      height: context.responsiveButtonHeight(),
                      decoration: BoxDecoration(
                        color: _getUserTypeColor(
                          controller.currentUserType.value ?? UserType.driver,
                        ),
                        borderRadius: context.responsiveBorderRadius(
                          mobile: 24,
                          tablet: 26,
                          desktop: 28,
                        ),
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
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Icon(
                                _getUserTypeIcon(
                                  controller.currentUserType.value ??
                                      UserType.driver,
                                ),
                                color: Colors.white,
                              ),
                        label: LayoutBuilder(
                          builder: (context, constraints) {
                            // Use shorter text on smaller screens
                            String text;
                            final isSmallScreen =
                                constraints.maxWidth <
                                context.responsiveSpacing(
                                  mobile: 200,
                                  tablet: 250,
                                  desktop: 300,
                                );

                            if (isSmallScreen) {
                              text = controller.isLoading.value
                                  ? 'Loading...'
                                  : controller.hasSearched.value
                                  ? 'Refresh'
                                  : 'Search';
                            } else {
                              final userTypeName =
                                  controller
                                      .currentUserType
                                      .value
                                      ?.displayName ??
                                  'Users';
                              text = controller.isLoading.value
                                  ? 'Loading $userTypeName...'
                                  : controller.hasSearched.value
                                  ? 'Refresh $userTypeName'
                                  : 'Show $userTypeName';
                            }

                            return Text(
                              text,
                              style: context.responsiveTextStyle(
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              textAlign: TextAlign.center,
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: context.responsiveSpacing()),

                  // Loading state and Results
                  if (controller.isLoading.value)
                    Container(
                      height: context.responsiveSpacing(
                        mobile: 180,
                        tablet: 200,
                        desktop: 220,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(strokeWidth: 3),
                            SizedBox(height: context.responsiveSpacing()),
                            Text(
                              'Loading ${controller.currentUserType.value?.displayName ?? 'users'}...',
                              style: context.responsiveTextStyle(
                                TextStyle(
                                  fontSize: 16,
                                  color: ThemeService.textColor.withOpacity(
                                    0.7,
                                  ),
                                ),
                              ),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (controller.hasSearched.value &&
                      controller.searchResults.isEmpty)
                    Container(
                      height: context.responsiveSpacing(
                        mobile: 180,
                        tablet: 200,
                        desktop: 220,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: context.responsiveIconSize(64),
                              color: Colors.grey[400],
                            ),
                            SizedBox(height: context.responsiveSpacing()),
                            Text(
                              'No results found',
                              style: context.responsiveTextStyle(
                                TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(
                              height: context.responsiveSpacing(
                                mobile: 6,
                                tablet: 8,
                                desktop: 10,
                              ),
                            ),
                            Text(
                              'Try adjusting your search or filters',
                              style: context.responsiveTextStyle(
                                TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[500],
                                ),
                              ),
                              textAlign: TextAlign.center,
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
                            onTap: () =>
                                controller.navigateToUserDetails(result),
                          ),
                        );
                      },
                    )
                  else
                    Container(
                      height: context.responsiveSpacing(
                        mobile: 180,
                        tablet: 200,
                        desktop: 220,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search,
                              size: context.responsiveIconSize(64),
                              color: Colors.grey[400],
                            ),
                            SizedBox(height: context.responsiveSpacing()),
                            Text(
                              'Click the button above to start searching',
                              style: context.responsiveTextStyle(
                                TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Bottom padding
                  SizedBox(height: context.responsiveSpacing()),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchResultCard(Map<String, dynamic> result) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                        Icon(Icons.verified, color: Colors.green, size: 16),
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
                const Icon(Icons.location_on, color: Colors.grey, size: 16),
                const SizedBox(width: 4),
                Text(
                  result['location'] ?? 'Location not specified',
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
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
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${result['rating'] ?? 0.0}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(width: 16),

                // Experience
                Row(
                  children: [
                    const Icon(Icons.work, color: Colors.grey, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${result['experience'] ?? 0} years',
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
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
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ],

            if (result['fleetSize'] != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.business, color: Colors.grey, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'Fleet Size: ${result['fleetSize']} vehicles',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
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
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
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
                    child: Text('View Details'),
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
                    child: Text('Contact'),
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
                      _buildFilterSection('Location', Icons.location_on, [
                        'Mumbai',
                        'Delhi',
                        'Bangalore',
                        'Chennai',
                        'Pune',
                        'Kolkata',
                      ]),

                      // Rating Filter
                      _buildFilterSection('Rating', Icons.star, [
                        '5 Stars',
                        '4+ Stars',
                        '3+ Stars',
                        'Any Rating',
                      ]),

                      // Experience Filter
                      _buildFilterSection('Experience', Icons.work, [
                        '1+ Years',
                        '3+ Years',
                        '5+ Years',
                        '10+ Years',
                      ]),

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
                      child: Text('Clear All'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(),
                      child: Text('Apply'),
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
        title: Text('Insert Test Users'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Choose the number of test users to create:'),
              const SizedBox(height: 16),

              // Quick options
              ListTile(
                leading: const Icon(Icons.flash_on, color: Colors.green),
                title: Text('Quick Setup'),
                subtitle: Text('5 users of each type'),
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
                leading: Icon(
                  Icons.business,
                  color: _getUserTypeColor(UserType.fleetOwner),
                ),
                title: Text('Fleet Owners Only'),
                subtitle: Text('Create 10 fleet owner users'),
                onTap: () => _createTestUsersForType(UserType.fleetOwner, 10),
              ),

              ListTile(
                leading: Icon(
                  Icons.badge,
                  color: _getUserTypeColor(UserType.broker),
                ),
                title: Text('Brokers Only'),
                subtitle: Text('Create 10 broker users'),
                onTap: () => _createTestUsersForType(UserType.broker, 10),
              ),

              ListTile(
                leading: Icon(
                  Icons.local_shipping,
                  color: _getUserTypeColor(UserType.transporter),
                ),
                title: Text('Transporters Only'),
                subtitle: Text('Create 10 transporter users'),
                onTap: () => _createTestUsersForType(UserType.transporter, 10),
              ),

              const Divider(),

              // Custom option
              ListTile(
                leading: const Icon(Icons.settings, color: Colors.blue),
                title: Text('Custom Amount'),
                subtitle: Text('Choose custom numbers for each type'),
                onTap: () => _showCustomTestDataDialog(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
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
        title: Text('Custom Test Data'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: fleetCountController,
              decoration: InputDecoration(
                labelText: 'Fleet Owners',
                prefixIcon: Icon(
                  Icons.business,
                  color: _getUserTypeColor(UserType.fleetOwner),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: brokerCountController,
              decoration: InputDecoration(
                labelText: 'Brokers',
                prefixIcon: Icon(
                  Icons.badge,
                  color: _getUserTypeColor(UserType.broker),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: transporterCountController,
              decoration: InputDecoration(
                labelText: 'Transporters',
                prefixIcon: Icon(
                  Icons.local_shipping,
                  color: _getUserTypeColor(UserType.transporter),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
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
            child: Text('Create'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection(
    String title,
    IconData icon,
    List<String> options,
  ) {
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
          _buildFilterSection('Vehicle Type', FontAwesomeIcons.truck, [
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
            'Tanker',
          ]),
        ];
      case UserType.fleetOwner:
        return [
          _buildFilterSection('Fleet Size', Icons.business, [
            '1-5 Vehicles',
            '6-15 Vehicles',
            '16-50 Vehicles',
            '50+ Vehicles',
          ]),
        ];
      case UserType.broker:
        return [
          _buildFilterSection('Specialization', Icons.business_center, [
            'International',
            'Domestic',
            'Heavy Machinery',
            'Perishables',
            'Chemicals',
          ]),
        ];
      case UserType.transporter:
        return [
          _buildFilterSection('Service Type', Icons.local_shipping, [
            'Door-to-Door',
            'Warehouse to Warehouse',
            'Express Delivery',
            'Bulk Transport',
          ]),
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
