import 'package:flutter/material.dart';

import '../extensions/tokens/app_colors.dart';
import '../extensions/tokens/app_radii.dart';

class CustomBottomSheetTheme {
  CustomBottomSheetTheme._();

  static BottomSheetThemeData forTokens({
    required Brightness brightness,
    required AppRadii radii,
    required AppColors colors,
  }) {
    final surface = colors.surfaceContainer;

    return BottomSheetThemeData(
      showDragHandle: true,
      backgroundColor: surface,
      modalBackgroundColor: surface,
      constraints: const BoxConstraints(minWidth: double.infinity),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radii.bottomSheet),
      ),
    );
  }
}
