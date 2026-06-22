import 'package:get/get.dart';

import 'package:pave/data/repositories/auth/i_auth_service.dart';
import 'package:pave/data/shared/controller/base_controller.dart';
import 'package:pave/data/shared/controller/mixins/field_errors_mixin.dart';
import 'package:pave/data/shared/controller/mixins/resend_timer_mixin.dart';
import 'package:pave/routes/routes.dart';

enum VerifyStep { email, emailOtp, phone, phoneOtp }

/// OTP-based email + phone verification flow controller.
///
/// Demonstrates composing 3 mixins (Savable, FieldErrors, ResendTimer) on
/// top of [BaseController].
class VerifyController extends BaseController
    with FieldErrorsMixin, ResendTimerMixin {
  VerifyController({this.startAtPhone = false})
      : _authService = Get.find<IAuthService>();

  final bool startAtPhone;
  final IAuthService _authService;

  final Rx<VerifyStep> step = VerifyStep.email.obs;

  final Rx<String> email = ''.obs;
  final Rx<String> phoneNumber = ''.obs;
  final Rx<String> code = ''.obs;

  @override
  void onInit() {
    super.onInit();
    initFieldErrors();
    initResendTimer();
    if (startAtPhone) step.value = VerifyStep.phone;
  }

  Future<void> sendEmailOtp() async {
    await handleAsyncOperation(() async {
      final cooldown = await _authService.emailSignIn(email.value);
      startResendTimer(cooldown);
      step.value = VerifyStep.emailOtp;
    });
  }

  Future<void> verifyEmailOtp() async {
    await handleAsyncOperation(() async {
      final tokens =
          await _authService.emailVerifyOtp(email.value, code.value);
      if (tokens != null) {
        await userSession.initializeAfterAuth();
        // Mock/offline app — no phone collection; email is enough to sign in.
        Get.offAllNamed<dynamic>(CustomRoutes.navigation);
      }
    });
  }

  Future<void> sendPhoneOtp() async {
    await handleAsyncOperation(() async {
      final cooldown = await _authService.phoneAdd(phoneNumber.value);
      startResendTimer(cooldown);
      step.value = VerifyStep.phoneOtp;
    });
  }

  Future<void> verifyPhoneOtp() async {
    await handleAsyncOperation(() async {
      await _authService.phoneVerifyOtp(phoneNumber.value, code.value);
      await userSession.refreshUserData();
      Get.offAllNamed<dynamic>(CustomRoutes.navigation);
    });
  }

  Future<void> resendCurrentStep() async {
    await handleAsyncOperation(() async {
      switch (step.value) {
        case VerifyStep.emailOtp:
          final cooldown = await _authService.emailResendOtp(email.value);
          startResendTimer(cooldown);
        case VerifyStep.phoneOtp:
          final cooldown =
              await _authService.phoneResendOtp(phoneNumber.value);
          startResendTimer(cooldown);
        case VerifyStep.email:
        case VerifyStep.phone:
          // No resend on input steps — call sendEmailOtp / sendPhoneOtp.
          break;
      }
    });
  }
}
