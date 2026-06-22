import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'package:pave/data/shared/controller/base_controller.dart';
import 'package:pave/routes/routes.dart';
import 'package:pave/ui/shared/widgets/pave_confetti.dart';
import 'package:pave/utils/constants/storage_keys.dart';
import 'package:pave/utils/local_storage/storage.dart';

/// Drives the 3-screen animated onboarding (guest-first; no backend).
class OnboardingController extends BaseController {
  static const pageCount = 3;

  final PageController pageController = PageController();
  final RxInt page = 0.obs;

  bool get isLast => page.value == pageCount - 1;

  void onPageChanged(int index) => page.value = index;

  void next() {
    if (isLast) {
      finish();
      return;
    }
    pageController.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  void skip() => finish();

  Future<void> finish() async {
    // Guest-first: persist completion locally before navigating away.
    await LocalStorage.instance()
        .saveData<bool>(StorageKeys.onboardingComplete, true);
    PaveConfetti.burst();
    Get.offAllNamed<dynamic>(CustomRoutes.navigation);
  }

  @override
  void onClose() {
    pageController.dispose();
    page.close();
    super.onClose();
  }
}
