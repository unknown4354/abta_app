import 'package:get/get.dart';
import '../services/logout_service.dart';

/// LogoutBinding provides dependency injection for logout-related services
class LogoutBinding extends Bindings {
  @override
  void dependencies() {
    // Register LogoutService as a permanent service
    Get.put<LogoutService>(LogoutService(), permanent: true);
  }
}
