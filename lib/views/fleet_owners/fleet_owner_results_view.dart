import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../common/user_detail_view.dart';
import '../../controllers/theme_service.dart';
import '../../services/search_filter_service.dart';
import '../../services/user_database_service.dart';
import '../../widgets/search_filter_widgets.dart';
import '../../widgets/user_database_tile.dart';
import '../../models/user_type.dart';
import '../../mixins/searchable_mixin.dart';

class FleetOwnerResultsController extends GetxController with SearchableMixin {
  UserDatabaseService? _userService;

  UserDatabaseService get userService {
    _userService ??= Get.find<UserDatabaseService>();
    return _userService!;
  }

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize searchable functionality for fleet owners
    initializeSearchable([], type: UserType.fleetOwner);
    _loadFleetOwners();
  }

  Future<void> _loadFleetOwners() async {
    isLoading.value = true;
    try {
      debugPrint('🔍 FleetOwnerResultsController: Loading fleet owners...');

      // Debug: Check specific user roles first
      await userService.checkUserRoles('7019853528');

      final users = await userService.searchUsers(
        '',
        userType: UserType.fleetOwner,
      );
      debugPrint(
          '🔍 FleetOwnerResultsController: Found ${users.length} fleet owners');

      // Debug: Check for specific user
      for (var user in users) {
        if (user['phoneNumber']?.toString().contains('7019853528') == true) {
          debugPrint(
              '✅ FleetOwnerResultsController: Found user ${user['name']} with phone 7019853528');
          debugPrint('   Roles: ${user['userRoles'] ?? [user['userType']]}');
        }
      }

      updateData(users);
    } catch (e) {
      debugPrint(
          '❌ FleetOwnerResultsController: Error loading fleet owners: $e');
      Get.snackbar(
        'Error',
        'Failed to load fleet owners: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshFleetOwners() async {
    await _loadFleetOwners();
  }

  void navigateToFleetOwnerDetail(Map<String, dynamic> fleetOwnerData) {
    // Convert references to required format
    final references = <Map<String, String>>[];
    if (fleetOwnerData['references'] is List) {
      for (var ref in fleetOwnerData['references']) {
        if (ref is Map) {
          references.add({
            'name': ref['name']?.toString() ?? 'Unknown',
            'phone': ref['phone']?.toString() ?? 'N/A',
          });
        }
      }
    }

    Get.to(() => UserDetailView(userData: fleetOwnerData));
  }
}

class FleetOwnerResultsView extends StatelessWidget {
  const FleetOwnerResultsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Ensure dependencies are available
    if (!Get.isRegistered<SearchFilterService>()) {
      Get.put<SearchFilterService>(SearchFilterService(), permanent: true);
    }

    final controller = Get.put(FleetOwnerResultsController());

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Fleet Owners',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: ThemeService.textColor,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: ThemeService.cardColor,
        elevation: 0,
        toolbarHeight: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: ThemeService.iconColor),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: ThemeService.iconColor, size: 20),
            onPressed: controller.refreshFleetOwners,
            tooltip: 'Refresh',
          ),
        ],
      ),
      backgroundColor: ThemeService.backgroundColor,
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            color: ThemeService.cardColor,
            child: Column(
              children: [
                // Search Bar with Filter Icon
                CompactSearchBar(
                  hintText: 'Search fleet owners...',
                  onFilterTap: () => AdvancedFilterSheet.show(
                    context,
                    userType: UserType.fleetOwner,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),

          // Results Summary
          Obx(() => SearchResultSummary(
                totalResults: controller.originalDataCount,
                filteredResults: controller.filteredDataCount,
              )),

          // Results List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value &&
                  controller.originalData.isEmpty) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (controller.filteredData.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.business_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        controller.originalData.isEmpty
                            ? 'No fleet owners found'
                            : 'No fleet owners match your search',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      if (controller.isDataFiltered) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your filters',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: controller.refreshFleetOwners,
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: controller.filteredData.length,
                  cacheExtent: 250.0, // Optimize cache extent
                  addRepaintBoundaries: true, // Prevent unnecessary repaints
                  addAutomaticKeepAlives: false, // Improve memory usage
                  physics:
                      const AlwaysScrollableScrollPhysics(), // Better scroll performance
                  itemBuilder: (context, index) {
                    final fleetOwner = controller.filteredData[index];
                    // Wrap each item in RepaintBoundary for performance
                    return RepaintBoundary(
                      key: ValueKey('fleet_owner_${fleetOwner['id'] ?? index}'),
                      child: UserDatabaseTile(
                        userData: fleetOwner,
                        onTap: () =>
                            controller.navigateToFleetOwnerDetail(fleetOwner),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
