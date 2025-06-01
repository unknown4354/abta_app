import 'package:get/get.dart';
import '../viewmodels/brokers_viewmodel.dart';

class BrokersBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BrokersViewModel>(() => BrokersViewModel());
  }
}
