import 'package:get/get.dart';
import '../viewmodels/directory_viewmodel.dart';

class DirectoryBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DirectoryViewModel>(() => DirectoryViewModel());
  }
}
