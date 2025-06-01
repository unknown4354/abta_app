import 'package:get/get.dart';
import '../viewmodels/otp/otp_verification_viewmodel.dart';

class OTPBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OTPVerificationViewModel>(() => OTPVerificationViewModel());
  }
}
