import 'package:get/get.dart';

import 'package:pave/ui/navigation/controller/nav_controller.dart';

class NavigationBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(NavigationController.new);
  }
}
