import 'package:flutter/material.dart';

import 'package:pave/config/brands/active_brand.dart';
import 'package:pave/utils/constants/colors.dart';

/// Semantic color tokens for custom UI surfaces.
///
/// **§5 cleanup:** open_eats's domain-leak colors (priceGreen,
/// heroFadeDefault, yellow400 for ratings) removed from this cross-cutting
/// extension. They belong in feature-local color files.
///
/// For Material widgets, use `context.colors` (ColorScheme).
/// For custom UI, use `context.appColors` (this extension).
///
/// Dark variant flips the slate scale (slate50 ↔ slate950, slate100 ↔ slate800,
/// etc.) so calling `appColors.slate100` in dark mode returns the equivalent
/// dark-side gray. Use the SCALE name and trust the theme to flip.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.surfaceSubtle,
    required this.surfaceContainer,
    required this.surfaceElevated,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.iconMuted,
    required this.borderDefault,
    required this.borderMuted,
    required this.success,
    required this.warning,
    required this.info,
    required this.selectedBackground,
    required this.slate50,
    required this.slate100,
    required this.slate200,
    required this.slate300,
    required this.slate400,
    required this.slate500,
    required this.slate600,
    required this.slate700,
    required this.slate800,
    required this.slate900,
    required this.slate950,
    required this.neutralBlack,
    required this.neutralWhite,
    required this.blue50,
    required this.blue100,
    required this.blue600,
    required this.blue700,
    required this.grey50,
    required this.grey100,
    required this.grey200,
    required this.grey300,
    required this.grey400,
    required this.grey500,
    required this.grey700,
    required this.green300,
    required this.green500,
    required this.green600,
    required this.glassDark,
    required this.glassLight,
    required this.glassDarkShadow,
    required this.glassLightShadow,
  });

  // === SURFACES ===
  final Color surfaceSubtle;
  final Color surfaceContainer;
  final Color surfaceElevated;

  // === TEXT ===
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  // === ICONS ===
  final Color iconPrimary;
  final Color iconSecondary;
  final Color iconMuted;

  // === BORDERS ===
  final Color borderDefault;
  final Color borderMuted;

  // === STATES ===
  final Color success;
  final Color warning;
  final Color info;

  // === UTILITY ===
  final Color selectedBackground;

  // === SLATE SCALE (flips in dark mode per designer specs) ===
  final Color slate50;
  final Color slate100;
  final Color slate200;
  final Color slate300;
  final Color slate400;
  final Color slate500;
  final Color slate600;
  final Color slate700;
  final Color slate800;
  final Color slate900;
  final Color slate950;

  // === NEUTRALS ===
  final Color neutralBlack;
  final Color neutralWhite;

  // === BLUE SCALE ===
  final Color blue50;
  final Color blue100;
  final Color blue600;
  final Color blue700;

  // === GREY SCALE ===
  final Color grey50;
  final Color grey100;
  final Color grey200;
  final Color grey300;
  final Color grey400;
  final Color grey500;
  final Color grey700;

  // === GREEN SCALE ===
  final Color green300;
  final Color green500;
  final Color green600;

  // === GLASS / BLUR ===
  final Color glassDark;
  final Color glassLight;
  final Color glassDarkShadow;
  final Color glassLightShadow;

  // === LIGHT THEME ===
  static AppColors get light => AppColors(
        surfaceSubtle: ConstantColors.surfaceSubtle,
        surfaceContainer: ConstantColors.surfaceContainer,
        surfaceElevated: ConstantColors.surfaceElevated,
        textPrimary: ConstantColors.textPrimary,
        textSecondary: ConstantColors.textSecondary,
        textMuted: ConstantColors.textMuted,
        iconPrimary: ConstantColors.textPrimary,
        iconSecondary: ConstantColors.textSecondary,
        iconMuted: ConstantColors.textMuted,
        borderDefault: ConstantColors.borderDefault,
        borderMuted: ConstantColors.borderMuted,
        success: ConstantColors.success,
        warning: ConstantColors.warning,
        info: ConstantColors.info,
        selectedBackground: ConstantColors.primaryLight,
        slate50: ConstantColors.slate50,
        slate100: ConstantColors.slate100,
        slate200: ConstantColors.slate200,
        slate300: ConstantColors.slate300,
        slate400: ConstantColors.slate400,
        slate500: ConstantColors.slate500,
        slate600: ConstantColors.slate600,
        slate700: ConstantColors.slate700,
        slate800: ConstantColors.slate800,
        slate900: ConstantColors.slate900,
        slate950: ConstantColors.slate950,
        neutralBlack: activeBrand.black,
        neutralWhite: activeBrand.white,
        blue50: activeBrand.primaryLighter,
        blue100: activeBrand.primaryLight,
        blue600: activeBrand.primary,
        blue700: activeBrand.primaryDark,
        grey50: ConstantColors.grey50,
        grey100: ConstantColors.grey100,
        grey200: ConstantColors.grey200,
        grey300: ConstantColors.grey300,
        grey400: ConstantColors.grey400,
        grey500: ConstantColors.grey500,
        grey700: ConstantColors.grey700,
        green300: ConstantColors.green300,
        green500: ConstantColors.green500,
        green600: ConstantColors.green600,
        glassDark: ConstantColors.glassDark,
        glassLight: ConstantColors.glassLight,
        glassDarkShadow: ConstantColors.glassDarkShadow,
        glassLightShadow: ConstantColors.glassLightShadow,
      );

  // === DARK THEME (ClickHouse — the only shipped theme in v1) ===
  // Obsidian black canvas, neon-volt accent, forest-green secondary, charcoal
  // borders, neutral (never warm/cool) gray ramp. The slate* scale is remapped
  // to a perfectly-neutral dark gray ramp so any legacy `appColors.slateX`
  // usage stays on-brand.
  static AppColors get dark => AppColors(
        surfaceSubtle: ConstantColors.chNearBlack,
        surfaceContainer: ConstantColors.chBlack,
        surfaceElevated: ConstantColors.chElevated,
        textPrimary: activeBrand.white,
        textSecondary: ConstantColors.chSilver,
        textMuted: ConstantColors.chMidGray,
        iconPrimary: activeBrand.white,
        iconSecondary: ConstantColors.chSilver,
        iconMuted: ConstantColors.chMidGray,
        borderDefault: ConstantColors.chCharcoal80,
        borderMuted: ConstantColors.chDeepCharcoal,
        success: ConstantColors.success,
        warning: ConstantColors.warning,
        info: ConstantColors.chSilver,
        selectedBackground: ConstantColors.forestGreen,
        // Neutral dark gray ramp (light → dark as the index climbs).
        slate50: const Color(0xFFF5F5F5),
        slate100: const Color(0xFFD4D4D4),
        slate200: ConstantColors.chSilver,
        slate300: const Color(0xFF808080),
        slate400: ConstantColors.chMidGray,
        slate500: const Color(0xFF404040),
        slate600: ConstantColors.chDeepCharcoal,
        slate700: const Color(0xFF262626),
        slate800: ConstantColors.chElevated,
        slate900: ConstantColors.chNearBlack,
        slate950: const Color(0xFF0A0A0A),
        neutralBlack: activeBrand.black,
        neutralWhite: activeBrand.white,
        // Brand ramp: blue600 is the canonical accent alias → neon-volt.
        blue50: activeBrand.primaryLighter, // dark forest
        blue100: activeBrand.primaryLight, // forest green
        blue600: activeBrand.primary, // neon volt
        blue700: activeBrand.primaryDark, // pale yellow
        grey50: const Color(0xFFF5F5F5),
        grey100: const Color(0xFFD4D4D4),
        grey200: ConstantColors.chSilver,
        grey300: const Color(0xFF808080),
        grey400: ConstantColors.chMidGray,
        grey500: const Color(0xFF404040),
        grey700: ConstantColors.chDeepCharcoal,
        green300: ConstantColors.green300,
        green500: ConstantColors.green500,
        green600: ConstantColors.forestGreen,
        glassDark: ConstantColors.glassDark,
        glassLight: const Color(0x14FFFFFF), // white @ ~8% for dark glass
        glassDarkShadow: ConstantColors.glassDarkShadow,
        glassLightShadow: ConstantColors.glassDarkShadow,
      );

  @override
  AppColors copyWith({
    Color? surfaceSubtle,
    Color? surfaceContainer,
    Color? surfaceElevated,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? iconPrimary,
    Color? iconSecondary,
    Color? iconMuted,
    Color? borderDefault,
    Color? borderMuted,
    Color? success,
    Color? warning,
    Color? info,
    Color? selectedBackground,
    Color? slate50,
    Color? slate100,
    Color? slate200,
    Color? slate300,
    Color? slate400,
    Color? slate500,
    Color? slate600,
    Color? slate700,
    Color? slate800,
    Color? slate900,
    Color? slate950,
    Color? neutralBlack,
    Color? neutralWhite,
    Color? blue50,
    Color? blue100,
    Color? blue600,
    Color? blue700,
    Color? grey50,
    Color? grey100,
    Color? grey200,
    Color? grey300,
    Color? grey400,
    Color? grey500,
    Color? grey700,
    Color? green300,
    Color? green500,
    Color? green600,
    Color? glassDark,
    Color? glassLight,
    Color? glassDarkShadow,
    Color? glassLightShadow,
  }) {
    return AppColors(
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      iconSecondary: iconSecondary ?? this.iconSecondary,
      iconMuted: iconMuted ?? this.iconMuted,
      borderDefault: borderDefault ?? this.borderDefault,
      borderMuted: borderMuted ?? this.borderMuted,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      selectedBackground: selectedBackground ?? this.selectedBackground,
      slate50: slate50 ?? this.slate50,
      slate100: slate100 ?? this.slate100,
      slate200: slate200 ?? this.slate200,
      slate300: slate300 ?? this.slate300,
      slate400: slate400 ?? this.slate400,
      slate500: slate500 ?? this.slate500,
      slate600: slate600 ?? this.slate600,
      slate700: slate700 ?? this.slate700,
      slate800: slate800 ?? this.slate800,
      slate900: slate900 ?? this.slate900,
      slate950: slate950 ?? this.slate950,
      neutralBlack: neutralBlack ?? this.neutralBlack,
      neutralWhite: neutralWhite ?? this.neutralWhite,
      blue50: blue50 ?? this.blue50,
      blue100: blue100 ?? this.blue100,
      blue600: blue600 ?? this.blue600,
      blue700: blue700 ?? this.blue700,
      grey50: grey50 ?? this.grey50,
      grey100: grey100 ?? this.grey100,
      grey200: grey200 ?? this.grey200,
      grey300: grey300 ?? this.grey300,
      grey400: grey400 ?? this.grey400,
      grey500: grey500 ?? this.grey500,
      grey700: grey700 ?? this.grey700,
      green300: green300 ?? this.green300,
      green500: green500 ?? this.green500,
      green600: green600 ?? this.green600,
      glassDark: glassDark ?? this.glassDark,
      glassLight: glassLight ?? this.glassLight,
      glassDarkShadow: glassDarkShadow ?? this.glassDarkShadow,
      glassLightShadow: glassLightShadow ?? this.glassLightShadow,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceContainer:
          Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      surfaceElevated:
          Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      iconPrimary: Color.lerp(iconPrimary, other.iconPrimary, t)!,
      iconSecondary: Color.lerp(iconSecondary, other.iconSecondary, t)!,
      iconMuted: Color.lerp(iconMuted, other.iconMuted, t)!,
      borderDefault: Color.lerp(borderDefault, other.borderDefault, t)!,
      borderMuted: Color.lerp(borderMuted, other.borderMuted, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      selectedBackground:
          Color.lerp(selectedBackground, other.selectedBackground, t)!,
      slate50: Color.lerp(slate50, other.slate50, t)!,
      slate100: Color.lerp(slate100, other.slate100, t)!,
      slate200: Color.lerp(slate200, other.slate200, t)!,
      slate300: Color.lerp(slate300, other.slate300, t)!,
      slate400: Color.lerp(slate400, other.slate400, t)!,
      slate500: Color.lerp(slate500, other.slate500, t)!,
      slate600: Color.lerp(slate600, other.slate600, t)!,
      slate700: Color.lerp(slate700, other.slate700, t)!,
      slate800: Color.lerp(slate800, other.slate800, t)!,
      slate900: Color.lerp(slate900, other.slate900, t)!,
      slate950: Color.lerp(slate950, other.slate950, t)!,
      neutralBlack: Color.lerp(neutralBlack, other.neutralBlack, t)!,
      neutralWhite: Color.lerp(neutralWhite, other.neutralWhite, t)!,
      blue50: Color.lerp(blue50, other.blue50, t)!,
      blue100: Color.lerp(blue100, other.blue100, t)!,
      blue600: Color.lerp(blue600, other.blue600, t)!,
      blue700: Color.lerp(blue700, other.blue700, t)!,
      grey50: Color.lerp(grey50, other.grey50, t)!,
      grey100: Color.lerp(grey100, other.grey100, t)!,
      grey200: Color.lerp(grey200, other.grey200, t)!,
      grey300: Color.lerp(grey300, other.grey300, t)!,
      grey400: Color.lerp(grey400, other.grey400, t)!,
      grey500: Color.lerp(grey500, other.grey500, t)!,
      grey700: Color.lerp(grey700, other.grey700, t)!,
      green300: Color.lerp(green300, other.green300, t)!,
      green500: Color.lerp(green500, other.green500, t)!,
      green600: Color.lerp(green600, other.green600, t)!,
      glassDark: Color.lerp(glassDark, other.glassDark, t)!,
      glassLight: Color.lerp(glassLight, other.glassLight, t)!,
      glassDarkShadow:
          Color.lerp(glassDarkShadow, other.glassDarkShadow, t)!,
      glassLightShadow:
          Color.lerp(glassLightShadow, other.glassLightShadow, t)!,
    );
  }
}
