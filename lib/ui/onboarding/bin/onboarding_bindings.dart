import 'package:get/get.dart';

import 'package:pave/ui/onboarding/controllers/onboarding_controller.dart';

class OnboardingBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(OnboardingController.new);
  }
}
