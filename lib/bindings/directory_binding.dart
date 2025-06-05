import 'package:get/get.dart';
import '../viewmodels/directory_viewmodel.dart';
import '../services/search_filter_service.dart';

class DirectoryBinding implements Bindings {
  @override
  void dependencies() {
    // Register SearchFilterService if not already registered
    if (!Get.isRegistered<SearchFilterService>()) {
      Get.put<SearchFilterService>(SearchFilterService(), permanent: true);
    }

    Get.lazyPut<DirectoryViewModel>(() => DirectoryViewModel());
  }
}
