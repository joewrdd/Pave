import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../extensions/tokens/app_borders.dart';
import '../extensions/tokens/app_colors.dart';
import '../extensions/tokens/app_opacity.dart';
import '../extensions/tokens/app_radii.dart';

/// **§5 fix vs open_eats:** `errorMaxLines` parallel between light/dark
/// (was 3 light vs 2 dark — drift). Now 3 in both modes.
class CustomTextFormFieldTheme {
  CustomTextFormFieldTheme._();

  static InputDecorationTheme forTokens({
    required Brightness brightness,
    required AppRadii radii,
    required AppBorders borders,
    required TextTheme textTheme,
    required AppColors colors,
    required AppOpacity opacity,
  }) {
    final hintColor = colors.textMuted;
    final labelStyle = textTheme.titleMedium?.copyWith(
      color: colors.textSecondary,
    );
    final hintStyle = textTheme.titleMedium?.copyWith(color: hintColor);

    OutlineInputBorder side(Color color, {double? width}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(radii.input),
        borderSide: BorderSide(width: width ?? borders.thin, color: color),
      );
    }

    return InputDecorationTheme(
      errorMaxLines: 3,
      prefixIconColor: colors.textSecondary,
      suffixIconColor: colors.textSecondary,
      labelStyle: labelStyle,
      hintStyle: hintStyle,
      floatingLabelStyle: TextStyle(
        color: colors.textPrimary.withValues(alpha: opacity.subtle),
      ),
      border: side(colors.borderDefault),
      enabledBorder: side(colors.borderDefault),
      focusedBorder: side(colors.textPrimary),
      errorBorder: side(ConstantColors.error),
      focusedErrorBorder: side(ConstantColors.error, width: borders.medium),
    );
  }
}
