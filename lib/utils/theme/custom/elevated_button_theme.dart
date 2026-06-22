import 'package:flutter/material.dart';

import 'package:pave/config/brands/active_brand.dart';

import '../extensions/tokens/app_colors.dart';
import '../extensions/tokens/app_opacity.dart';
import '../extensions/tokens/app_radii.dart';
import '../extensions/tokens/app_spacing.dart';

class CustomElevatedButtonTheme {
  CustomElevatedButtonTheme._();

  static ElevatedButtonThemeData forTokens({
    required Brightness brightness,
    required AppRadii radii,
    required AppSpacing spacing,
    required TextTheme textTheme,
    required AppColors colors,
    required AppOpacity opacity,
  }) {
    final disabledFill = colors.textSecondary.withValues(alpha: opacity.scrim);
    // ClickHouse: neon-volt CTA carries black text for maximum contrast.
    final textStyle = textTheme.titleLarge?.copyWith(
      color: colors.neutralBlack,
      fontWeight: FontWeight.w700,
      fontVariations: const [FontVariation('wght', 700)],
    );

    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0.0,
        foregroundColor: colors.neutralBlack,
        backgroundColor: activeBrand.primary,
        disabledForegroundColor: disabledFill,
        disabledBackgroundColor: disabledFill,
        side: BorderSide(color: activeBrand.primary),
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
