import 'package:get/get.dart';
import '../viewmodels/profile_viewmodel.dart';

class ProfileBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileViewModel>(() => ProfileViewModel());
  }
}
