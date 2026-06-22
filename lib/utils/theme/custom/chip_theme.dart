import 'package:flutter/material.dart';

import 'package:pave/config/brands/active_brand.dart';

import '../extensions/tokens/app_colors.dart';
import '../extensions/tokens/app_opacity.dart';
import '../extensions/tokens/app_spacing.dart';

class CustomChipTheme {
  CustomChipTheme._();

  static ChipThemeData forTokens({
    required Brightness brightness,
    required AppSpacing spacing,
    required AppColors colors,
    required AppOpacity opacity,
  }) {
    return ChipThemeData(
      disabledColor: colors.textSecondary.withValues(alpha: opacity.scrim),
      // ClickHouse: selected chip is neon-volt → black label/checkmark.
      labelStyle: TextStyle(color: colors.neutralBlack),
      selectedColor: activeBrand.primary,
      padding: EdgeInsets.all(spacing.md),
      checkmarkColor: colors.neutralBlack,
    );
  }
}
