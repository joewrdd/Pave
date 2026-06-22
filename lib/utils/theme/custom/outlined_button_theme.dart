import 'package:flutter/material.dart';

import '../extensions/tokens/app_colors.dart';
import '../extensions/tokens/app_radii.dart';
import '../extensions/tokens/app_spacing.dart';

/// **§5 fix vs open_eats:** filename corrected (was `outlined_buttom_theme.dart`).
class CustomOutlinedButtonTheme {
  CustomOutlinedButtonTheme._();

  static OutlinedButtonThemeData forTokens({
    required Brightness brightness,
    required AppRadii radii,
    required AppSpacing spacing,
    required TextTheme textTheme,
    required AppColors colors,
  }) {
    final textStyle = textTheme.titleLarge?.copyWith(
      color: colors.textPrimary,
      fontWeight: FontWeight.w600,
      fontVariations: const [FontVariation('wght', 590)],
    );

    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        elevation: 0.0,
        foregroundColor: colors.textPrimary,
        side: BorderSide(color: colors.borderDefault),
        splashFactory: NoSplash.splashFactory,
        overlayColor: Colors.transparent,
        textStyle: textStyle,
        padding: EdgeInsets.symmetric(
          vertical: spacing.textField,
          horizontal: spacing.lg,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radii.button),
        ),
      ),
    );
  }
}
