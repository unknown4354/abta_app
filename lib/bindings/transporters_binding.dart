import 'package:get/get.dart';
import '../viewmodels/transporters_viewmodel.dart';

class TransportersBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TransportersViewModel>(() => TransportersViewModel());
  }
}
