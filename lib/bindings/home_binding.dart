import 'package:get/get.dart';
import '../viewmodels/home_viewmodel.dart';

class HomeBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeViewModel>(() => HomeViewModel());
  }
}
