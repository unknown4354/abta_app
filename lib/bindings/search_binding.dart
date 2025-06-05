import 'package:get/get.dart';
import '../services/search_filter_service.dart';
import '../controllers/unified_search_controller.dart';

class SearchBinding implements Bindings {
  @override
  void dependencies() {
    // Register SearchFilterService first
    if (!Get.isRegistered<SearchFilterService>()) {
      Get.put<SearchFilterService>(SearchFilterService(), permanent: true);
    }

    // Then register UnifiedSearchController which depends on SearchFilterService
    if (!Get.isRegistered<UnifiedSearchController>()) {
      Get.put<UnifiedSearchController>(UnifiedSearchController());
    }
  }
}
