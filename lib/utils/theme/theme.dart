import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:pave/config/brands/active_brand.dart';

import 'custom/appbar_theme.dart';
import 'custom/bottom_sheet_theme.dart';
import 'custom/checkbox_theme.dart';
import 'custom/chip_theme.dart';
import 'custom/elevated_button_theme.dart';
import 'custom/outlined_button_theme.dart';
import 'custom/text_button_theme.dart';
import 'custom/text_field_theme.dart';
import 'custom/text_theme.dart';
import 'extensions/extensions.dart';
import 'responsive/responsive.dart';

/// Builds [ThemeData] for a given (brightness, tier) tuple.
///
/// Memoized via `_ThemeCache` in `app.dart` so we build at most 12 themes
/// (6 tiers × 2 brightnesses) per app session.
class AppThemeBuilder {
  AppThemeBuilder._();

  static ThemeData buildTheme(Brightness brightness, ResponsiveTier tier) {
    final isLight = brightness == Brightness.light;

    final textTheme = ResponsiveTextThemeBuilder.build(tier, brightness);
    final spacing = ResponsiveSpacingBuilder.build(tier);
    final componentSizes = AppComponentSizes.forTier(tier);
    final iconSizes = AppIconSizes.forTier(tier);
    const radii = AppRadii();
    const borders = AppBorders();
    final appColors = isLight ? AppColors.light : AppColors.dark;
    const opacity = AppOpacity();

    return ThemeData(
      // Brand font is null by default; set per-brand via BrandProfile.
      fontFamily: activeBrand.fontFamily,
      brightness: brightness,
      primaryColor: activeBrand.primary,
      scaffoldBackgroundColor: appColors.surfaceContainer,
      colorScheme: isLight
          ? ColorScheme.light(
              primary: activeBrand.primary,
              onPrimary: appColors.neutralWhite,
              secondary: appColors.textSecondary,
              onSecondary: appColors.neutralWhite,
              surface: appColors.surfaceContainer,
              onSurface: appColors.textPrimary,
              error: const Color(0xFFDC2626),
              onError: appColors.neutralWhite,
              outline: appColors.borderMuted,
            )
          : ColorScheme.dark(
              primary: activeBrand.primary,
              // ClickHouse: text on neon-volt must be black for contrast.
              onPrimary: appColors.neutralBlack,
              secondary: activeBrand.primaryLight, // forest green
              onSecondary: appColors.neutralWhite,
              surface: appColors.surfaceContainer,
              onSurface: appColors.textPrimary,
              error: const Color(0xFFDC2626),
              onError: appColors.neutralWhite,
              outline: appColors.borderDefault, // charcoal @ 80%
            ),
      extensions: <ThemeExtension<dynamic>>[
        appColors,
        spacing,
        radii,
        const AppShadows(),
        const AppMotion(),
        opacity,
        borders,
        const AppBlurs(),
        componentSizes,
        iconSizes,
        AppTheme.forTier(tier),
        AppTypography.fromTextTheme(textTheme, brightness, tier),
        isLight ? AppGradients.light : AppGradients.dark,
        isLight ? AppGlows.light : AppGlows.dark,
      ],
      textTheme: textTheme,
      chipTheme: CustomChipTheme.forTokens(
        brightness: brightness,
        spacing: spacing,
        colors: appColors,
        opacity: opacity,
      ),
      appBarTheme: CustomAppBarTheme.forTokens(
        brightness: brightness,
        iconSizes: iconSizes,
        textTheme: textTheme,
        colors: appColors,
      ),
      checkboxTheme: CustomCheckboxTheme.forTokens(
        brightness: brightness,
        radii: radii,
        colors: appColors,
      ),
      bottomSheetTheme: CustomBottomSheetTheme.forTokens(
        brightness: brightness,
        radii: radii,
        colors: appColors,
      ),
      elevatedButtonTheme: CustomElevatedButtonTheme.forTokens(
        brightness: brightness,
        radii: radii,
        spacing: spacing,
        textTheme: textTheme,
        colors: appColors,
        opacity: opacity,
      ),
      outlinedButtonTheme: CustomOutlinedButtonTheme.forTokens(
        brightness: brightness,
        radii: radii,
        spacing: spacing,
        textTheme: textTheme,
        colors: appColors,
      ),
      textButtonTheme: CustomTextButtonTheme.forTokens(
        brightness: brightness,
        radii: radii,
        spacing: spacing,
        textTheme: textTheme,
        colors: appColors,
        opacity: opacity,
      ),
      inputDecorationTheme: CustomTextFormFieldTheme.forTokens(
        brightness: brightness,
        radii: radii,
        borders: borders,
        textTheme: textTheme,
        colors: appColors,
        opacity: opacity,
      ),
      textSelectionTheme: TextSelectionThemeData(
        selectionColor:
            appColors.textSecondary.withValues(alpha: opacity.disabled),
        cursorColor: appColors.textPrimary,
        selectionHandleColor: appColors.textPrimary,
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        primaryColor: activeBrand.primary,
        brightness: isLight ? null : Brightness.dark,
        textTheme: CupertinoTextThemeData(
          textStyle: TextStyle(color: appColors.textPrimary),
        ),
      ),
    );
  }

  // Static fallbacks (Medium tier) for `theme:` / `darkTheme:` properties on
  // [GetMaterialApp] / [MaterialApp]. These are the initial themes; the
  // tier-correct theme is swapped in via `app.dart`'s builder + cache.
  static ThemeData get lightTheme =>
      buildTheme(Brightness.light, ResponsiveTier.medium);

  static ThemeData get darkTheme =>
      buildTheme(Brightness.dark, ResponsiveTier.medium);
}
