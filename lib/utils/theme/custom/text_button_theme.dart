import 'package:flutter/material.dart';

import '../extensions/tokens/app_colors.dart';
import '../extensions/tokens/app_opacity.dart';
import '../extensions/tokens/app_radii.dart';
import '../extensions/tokens/app_spacing.dart';

class CustomTextButtonTheme {
  CustomTextButtonTheme._();

  static TextButtonThemeData forTokens({
    required Brightness brightness,
    required AppRadii radii,
    required AppSpacing spacing,
    required TextTheme textTheme,
    required AppColors colors,
    required AppOpacity opacity,
  }) {
    final isLight = brightness == Brightness.light;
    final disabledFill = colors.textSecondary.withValues(alpha: opacity.scrim);

    final textStyle = textTheme.labelLarge?.copyWith(
      color: isLight ? colors.neutralWhite : colors.neutralBlack,
      fontWeight: isLight ? FontWeight.w500 : FontWeight.w600,
      fontVariations: [FontVariation('wght', isLight ? 510 : 590)],
    );

    return TextButtonThemeData(
      style: TextButton.styleFrom(
        elevation: 0.0,
        foregroundColor: isLight ? colors.neutralWhite : colors.neutralBlack,
        backgroundColor: isLight ? colors.neutralBlack : colors.neutralWhite,
        iconColor: isLight ? colors.neutralWhite : colors.neutralBlack,
        disabledForegroundColor: disabledFill,
        disabledBackgroundColor: disabledFill,
        padding: EdgeInsets.symmetric(vertical: spacing.textField),
        splashFactory: NoSplash.splashFactory,
        overlayColor: Colors.transparent,
        textStyle: textStyle,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radii.button),
        ),
      ),
    );
  }
}
