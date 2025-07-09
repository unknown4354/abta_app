import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../common/user_detail_view.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/theme_controller.dart';
import '../../services/search_filter_service.dart';
import '../../services/user_database_service.dart';
import '../../widgets/search_filter_widgets.dart';
import '../../widgets/user_database_tile.dart';
import '../../models/user_type.dart';
import '../../mixins/searchable_mixin.dart';

class DriverResultsController extends GetxController with SearchableMixin {
  UserDatabaseService? _userService;

  UserDatabaseService get userService {
    _userService ??= Get.find<UserDatabaseService>();
    return _userService!;
  }

  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize searchable functionality for drivers
    initializeSearchable([], type: UserType.driver);
    _loadDrivers();
  }

  Future<void> _loadDrivers() async {
    isLoading.value = true;
    try {
      debugPrint('🔍 DriverResultsController: Loading drivers...');
      final users = await userService.searchUsers(
        '',
        userType: UserType.driver,
      );
      debugPrint('🔍 DriverResultsController: Found ${users.length} drivers');

      // Debug: Check for specific user
      for (var user in users) {
        if (user['phoneNumber']?.toString().contains('7019853528') == true) {
          debugPrint(
              '✅ DriverResultsController: Found user ${user['name']} with phone 7019853528');
          debugPrint('   Roles: ${user['userRoles'] ?? [user['userType']]}');
        }
      }

      updateData(users);
    } catch (e) {
      debugPrint('❌ DriverResultsController: Error loading drivers: $e');
      Get.snackbar(
        'Error',
        'Failed to load drivers: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshDrivers() async {
    await _loadDrivers();
  }

  void navigateToDriverDetail(Map<String, dynamic> driverData) {
    // Convert references to required format
    final references = <Map<String, String>>[];
    if (driverData['references'] is List) {
      for (var ref in driverData['references']) {
        if (ref is Map) {
          references.add({
            'name': ref['name']?.toString() ?? 'Unknown',
            'phone': ref['phone']?.toString() ?? 'N/A',
          });
        }
      }
    }

    Get.to(() => UserDetailView(userData: driverData));
  }

  String _formatLanguages(dynamic languages) {
    if (languages == null) return 'N/A';
    if (languages is List) {
      return languages.join(', ');
    }
    return languages.toString();
  }

  String? _formatTruckTypes(dynamic truckTypes) {
    if (truckTypes == null) return null;
    if (truckTypes is List) {
      return truckTypes.take(2).join(', ') +
          (truckTypes.length > 2 ? '...' : '');
    }
    return truckTypes.toString();
  }
}

class DriverResultsView extends StatelessWidget {
  const DriverResultsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Ensure dependencies are available
    if (!Get.isRegistered<SearchFilterService>()) {
      Get.put<SearchFilterService>(SearchFilterService(), permanent: true);
    }

    final controller = Get.put(DriverResultsController());

    return GetBuilder<ThemeController>(
      builder: (themeController) => Scaffold(
        appBar: AppBar(
          title: Text(
            'Drivers',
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
              icon:
                  Icon(Icons.refresh, color: ThemeService.iconColor, size: 20),
              onPressed: controller.refreshDrivers,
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
                    hintText: 'Search drivers...',
                    onFilterTap: () => AdvancedFilterSheet.show(
                      context,
                      userType: UserType.driver,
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
                          Icons.engineering_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          controller.originalData.isEmpty
                              ? 'No drivers found'
                              : 'No drivers match your search',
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
                  onRefresh: controller.refreshDrivers,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: controller.filteredData.length,
                    cacheExtent: 250.0, // Optimize cache extent
                    addRepaintBoundaries: true, // Prevent unnecessary repaints
                    addAutomaticKeepAlives: false, // Improve memory usage
                    itemBuilder: (context, index) {
                      final driver = controller.filteredData[index];
                      // Wrap each item in RepaintBoundary for performance
                      return RepaintBoundary(
                        key: ValueKey('driver_${driver['id'] ?? index}'),
                        child: UserDatabaseTile(
                          userData: driver,
                          onTap: () =>
                              controller.navigateToDriverDetail(driver),
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
