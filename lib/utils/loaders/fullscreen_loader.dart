import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/colors.dart';
import '../theme/extensions/extensions.dart';
import 'animation.dart';

/// Full-screen modal loader. Use sparingly — prefer inline loading state
/// (BaseController.isLoading) for most cases.
class CustomFullScreenLoader {
  CustomFullScreenLoader._();

  static void openLoadingDialog(String text, String animation) {
    final isDark = Get.context?.isDark ?? false;
    final bg = isDark ? ConstantColors.surfaceDark : ConstantColors.surfaceLight;

    showDialog<void>(
      barrierColor: bg,
      context: Get.overlayContext!,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Container(
          color: bg,
          width: double.infinity,
          height: double.infinity,
          child: Center(
            child: AnimationLoaderWidget(
              text: text,
              animation: animation,
              animationType: AnimationType.gif,
            ),
          ),
        ),
      ),
    );
  }

  static void stopLoading() {
    Navigator.of(Get.overlayContext!).pop();
  }
}
