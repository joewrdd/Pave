import 'package:get/get.dart';

import 'package:pave/ui/auth/controllers/verify_controller.dart';

class VerifyBindings extends Bindings {
  VerifyBindings({this.startAtPhone = false});
  final bool startAtPhone;

  @override
  void dependencies() {
    Get.lazyPut(() => VerifyController(startAtPhone: startAtPhone));
  }
}
