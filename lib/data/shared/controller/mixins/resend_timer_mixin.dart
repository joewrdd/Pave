import 'dart:async';

import 'package:get/get.dart';

import '../base_controller.dart';

/// OTP resend cooldown countdown.
mixin ResendTimerMixin on BaseController {
  final RxInt _resendCountdown = 0.obs;
  Timer? _resendTimer;

  int get resendCountdown => _resendCountdown.value;
  bool get isResendReady => _resendCountdown.value == 0;

  /// Formatted MM:SS countdown text.
  String get resendTimerText {
    final minutes = (_resendCountdown.value ~/ 60).toString().padLeft(2, '0');
    final seconds = (_resendCountdown.value % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void initResendTimer() {
    registerDisposer(_disposeResendTimer);
  }

  void startResendTimer(int seconds) {
    _resendTimer?.cancel();
    _resendCountdown.value = seconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      _resendCountdown.value--;
      if (_resendCountdown.value <= 0) timer.cancel();
    });
  }

  void cancelResendTimer() {
    _resendTimer?.cancel();
    _resendCountdown.value = 0;
  }

  void _disposeResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = null;
    _resendCountdown.close();
  }
}
