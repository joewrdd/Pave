import 'package:get/get.dart';

import 'package:pave/data/shared/controller/base_controller.dart';
import 'package:pave/routes/routes.dart';

class GettingStartedController extends BaseController {
  Future<void> signInWithGoogle() async {
    await handleAsyncOperation(() async {
      final tokens = await userSession.loginWithGoogle();
      if (tokens != null) {
        await userSession.initializeAfterAuth();
        Get.offAllNamed<dynamic>(CustomRoutes.navigation);
      }
    });
  }

  Future<void> signInWithApple() async {
    await handleAsyncOperation(() async {
      final tokens = await userSession.loginWithApple();
      if (tokens != null) {
        await userSession.initializeAfterAuth();
        Get.offAllNamed<dynamic>(CustomRoutes.navigation);
      }
    });
  }

  void continueWithEmail() {
    Get.toNamed<dynamic>(CustomRoutes.verify);
  }

  /// Entry-screen only — skip auth and head into onboarding as a guest.
  void continueAsGuest() {
    Get.offAllNamed<dynamic>(CustomRoutes.onboarding);
  }
}
