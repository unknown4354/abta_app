import 'package:get/get.dart';
import '../services/search_filter_service.dart';
import '../services/user_database_service.dart';
import '../controllers/unified_search_controller.dart';

class SearchBinding implements Bindings {
  @override
  void dependencies() {
    // Register SearchFilterService first
    if (!Get.isRegistered<SearchFilterService>()) {
      Get.put<SearchFilterService>(SearchFilterService(), permanent: true);
    }

    // Register UserDatabaseService
    if (!Get.isRegistered<UserDatabaseService>()) {
      Get.put<UserDatabaseService>(UserDatabaseService(), permanent: true);
    }

    // Then register UnifiedSearchController which depends on both services
    if (!Get.isRegistered<UnifiedSearchController>()) {
      Get.put<UnifiedSearchController>(UnifiedSearchController());
    }
  }
}
