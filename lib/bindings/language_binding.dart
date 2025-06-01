import 'package:get/get.dart';
import '../controllers/language_controller.dart';
import '../viewmodels/language/language_viewmodel.dart';

class LanguageBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LanguageController>(() => LanguageController(), fenix: true);
    Get.lazyPut<LanguageViewModel>(() => LanguageViewModel());
  }
}
