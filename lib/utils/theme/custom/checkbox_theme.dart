import 'package:flutter/material.dart';

import 'package:pave/config/brands/active_brand.dart';

import '../extensions/tokens/app_colors.dart';
import '../extensions/tokens/app_radii.dart';

class CustomCheckboxTheme {
  CustomCheckboxTheme._();

  static CheckboxThemeData forTokens({
    required Brightness brightness,
    required AppRadii radii,
    required AppColors colors,
  }) {
    return CheckboxThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radii.xs),
      ),
      checkColor: WidgetStateProperty.resolveWith(
        (_) => colors.neutralBlack,
      ),
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return activeBrand.primary;
        }
        return Colors.transparent;
      }),
    );
  }
}
