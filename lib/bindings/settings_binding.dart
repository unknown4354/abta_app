import 'package:get/get.dart';
import '../viewmodels/settings_viewmodel.dart';

class SettingsBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsViewModel>(() => SettingsViewModel());
  }
}
