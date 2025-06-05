import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'broker_detail_view.dart';
import '../../controllers/theme_service.dart';
import '../../controllers/theme_controller.dart';
import '../../services/search_filter_service.dart';
import '../../services/user_database_service.dart';
import '../../widgets/search_filter_widgets.dart';
import '../../widgets/user_database_tile.dart';
import '../../models/user_type.dart';
import '../../mixins/searchable_mixin.dart';

class BrokerResultsController extends GetxController with SearchableMixin {
  final UserDatabaseService _userService = Get.find<UserDatabaseService>();
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize searchable functionality for brokers
    initializeSearchable([], type: UserType.broker);
    _loadBrokers();
  }

  Future<void> _loadBrokers() async {
    isLoading.value = true;
    try {
      final users = await _userService.searchUsers(
        '',
        userType: UserType.broker,
      );
      updateData(users);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to load brokers: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshBrokers() async {
    await _loadBrokers();
  }

  void navigateToBrokerDetail(Map<String, dynamic> brokerData) {
    // Convert references to required format
    final references = <Map<String, String>>[];
    if (brokerData['references'] is List) {
      for (var ref in brokerData['references']) {
        if (ref is Map) {
          references.add({
            'name': ref['name']?.toString() ?? 'Unknown',
            'phone': ref['phone']?.toString() ?? 'N/A',
          });
        }
      }
    }

    Get.to(() => BrokerDetailView(
          name: brokerData['name'] ?? 'Unknown Broker',
          phone: brokerData['phone'] ?? 'N/A',
          licenseNumber: brokerData['licenseNumber'] ?? 'N/A',
          homeLocation: brokerData['location'] ?? 'N/A',
          languagesSpoken: brokerData['languagesSpoken'] ?? 'N/A',
          yearsOfExperience: brokerData['experience'] ?? 0,
          preferredTruckType: brokerData['vehicleType'] ?? 'N/A',
          preferredRoutes: brokerData['preferredRoutes'] ??
              brokerData['operatingAreas'] ??
              'N/A',
          references: references,
          imageUrl: brokerData['imageUrl'] ?? '',
        ));
  }
}

class BrokerResultsView extends StatelessWidget {
  const BrokerResultsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Ensure dependencies are available
    if (!Get.isRegistered<SearchFilterService>()) {
      Get.put<SearchFilterService>(SearchFilterService(), permanent: true);
    }

    final controller = Get.put(BrokerResultsController());

    return GetBuilder<ThemeController>(
      builder: (themeController) => Scaffold(
        appBar: AppBar(
          title: Text(
            'Verified Brokers',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: ThemeService.textColor,
            ),
          ),
          backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: ThemeService.iconColor),
            onPressed: () => Get.back(),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh, color: ThemeService.iconColor),
              onPressed: controller.refreshBrokers,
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
                  // Search Bar
                  CompactSearchBar(
                    hintText: 'Search brokers...',
                    onFilterTap: () => AdvancedFilterSheet.show(
                      context,
                      userType: UserType.broker,
                    ),
                  ),

                  // Filter Chips
                  FilterChipsRow(
                    userType: UserType.broker,
                    showSortOption: true,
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
                          Icons.handshake_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          controller.originalData.isEmpty
                              ? 'No brokers found'
                              : 'No brokers match your search',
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
                  onRefresh: controller.refreshBrokers,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: controller.filteredData.length,
                    itemBuilder: (context, index) {
                      final broker = controller.filteredData[index];
                      return UserDatabaseTile(
                        userData: broker,
                        onTap: () => controller.navigateToBrokerDetail(broker),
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
