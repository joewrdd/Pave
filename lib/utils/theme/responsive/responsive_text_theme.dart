import 'package:flutter/material.dart';

import 'package:pave/utils/constants/colors.dart';

import 'responsive_tier.dart';

/// Builds a tier-specific [TextTheme] from the designer's exact font-size
/// tables.
///
/// **§5 cleanup:** light and dark variants now define the same set of slots
/// (open_eats had `titleSmall` only in dark — drift removed).
///
/// Letter spacing is computed per-tier: `fontSize * (percent / 100)`.
/// Font weights match the typography tokens; variable-font axes used where
/// the brand font supports them.
class ResponsiveTextThemeBuilder {
  ResponsiveTextThemeBuilder._();

  // ── Font-size tables ─────────────────────────────────────────────
  //
  // Tier order matches `ResponsiveTier.values`:
  //   index 0: small
  //   index 1: medium
  //   index 2: large
  //   index 3: miniTablet  ← extrapolated: (large + tablet) / 2
  //   index 4: tablet
  //   index 5: tabletLarge ← extrapolated: tablet + (tablet - large)

  static const _display = [30.0, 32.0, 34.0, 35.0, 36.0, 38.0];
  static const _headlineLg = [26.0, 28.0, 30.0, 31.0, 32.0, 34.0];
  static const _headlineMd = [22.0, 24.0, 26.0, 27.0, 28.0, 30.0];
  static const _headlineSm = [19.0, 20.0, 21.0, 21.5, 22.0, 23.0];
  static const _titleLg = [17.0, 18.0, 19.0, 19.5, 20.0, 21.0];
  static const _titleMd = [14.0, 15.0, 16.0, 16.5, 17.0, 18.0];
  static const _titleSm = [13.0, 14.0, 15.0, 15.5, 16.0, 17.0];
  static const _bodyLg = [16.0, 17.0, 18.0, 18.5, 19.0, 20.0];
  static const _bodyMd = [15.0, 16.0, 17.0, 17.5, 18.0, 19.0];
  static const _bodySm = [13.0, 14.0, 15.0, 15.5, 16.0, 17.0];
  static const _labelLg = [13.0, 14.0, 15.0, 15.5, 16.0, 17.0];
  static const _labelMd = [12.0, 12.5, 13.5, 14.0, 14.5, 15.5];
  static const _labelSm = [11.0, 11.0, 12.0, 12.5, 13.0, 14.0];

  static const double _bodyLgPct = -2.0;
  static const double _bodyMdPct = -1.0;
  static const double _titleMdPct = -1.0;

  static double _size(List<double> table, ResponsiveTier tier) =>
      table[tier.index];

  static double _ls(double fontSize, double pct) => fontSize * (pct / 100);

  static TextTheme build(ResponsiveTier tier, Brightness brightness) {
    final isLight = brightness == Brightness.light;

    final primary =
        isLight ? ConstantColors.textPrimary : ConstantColors.textOnDark;
    const slate500 = ConstantColors.slate500;
    const slate600 = ConstantColors.slate600;
    const slate800 = ConstantColors.slate800;
    const textMuted = ConstantColors.textMuted;

    final displaySize = _size(_display, tier);
    final headlineLgSize = _size(_headlineLg, tier);
    final headlineMdSize = _size(_headlineMd, tier);
    final headlineSmSize = _size(_headlineSm, tier);
    final titleLgSize = _size(_titleLg, tier);
    final titleMdSize = _size(_titleMd, tier);
    final titleSmSize = _size(_titleSm, tier);
    final bodyLgSize = _size(_bodyLg, tier);
    final bodyMdSize = _size(_bodyMd, tier);
    final bodySmSize = _size(_bodySm, tier);
    final labelLgSize = _size(_labelLg, tier);
    final labelMdSize = _size(_labelMd, tier);
    final labelSmSize = _size(_labelSm, tier);

    return TextTheme(
      // ClickHouse: weight 900 is the weapon — the heavy display IS the
      // personality. Hero/display headlines carry Inter Black.
      displayLarge: TextStyle(
        fontSize: displaySize,
        fontWeight: FontWeight.w900,
        fontVariations: const [FontVariation('wght', 900)],
        letterSpacing: -0.5,
        height: 1.0,
        color: primary,
      ),
      headlineLarge: TextStyle(
        fontSize: headlineLgSize,
        fontWeight: FontWeight.w800,
        fontVariations: const [FontVariation('wght', 800)],
        letterSpacing: -0.3,
        height: 1.05,
        color: primary,
      ),
      headlineMedium: TextStyle(
        fontSize: headlineMdSize,
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation('wght', 590)],
        color: primary,
      ),
      headlineSmall: TextStyle(
        fontSize: headlineSmSize,
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation('wght', 590)],
        color: primary,
      ),
      titleLarge: TextStyle(
        fontSize: titleLgSize,
        fontWeight: isLight ? FontWeight.w500 : FontWeight.w600,
        fontVariations: [FontVariation('wght', isLight ? 510 : 590)],
        color: primary,
      ),
      titleMedium: TextStyle(
        fontSize: titleMdSize,
        fontWeight: FontWeight.w500,
        fontVariations: const [FontVariation('wght', 510)],
        color: primary,
        letterSpacing: _ls(titleMdSize, _titleMdPct),
      ),
      titleSmall: TextStyle(
        fontSize: titleSmSize,
        fontWeight: FontWeight.w400,
        fontVariations: const [FontVariation('wght', 410)],
        color: isLight ? slate500 : textMuted,
      ),
      bodyLarge: TextStyle(
        fontSize: bodyLgSize,
        fontWeight: FontWeight.w500,
        fontVariations: const [FontVariation('wght', 510)],
        color: primary,
        letterSpacing: _ls(bodyLgSize, _bodyLgPct),
      ),
      bodyMedium: TextStyle(
        fontSize: bodyMdSize,
        fontWeight: FontWeight.w400,
        fontVariations: const [FontVariation('wght', 410)],
        color: isLight ? slate600 : primary,
        letterSpacing: _ls(bodyMdSize, _bodyMdPct),
      ),
      bodySmall: TextStyle(
        fontSize: bodySmSize,
        fontWeight: FontWeight.w400,
        fontVariations: const [FontVariation('wght', 410)],
        color: isLight ? slate500 : textMuted,
      ),
      labelLarge: TextStyle(
        fontSize: labelLgSize,
        fontWeight: FontWeight.w500,
        fontVariations: const [FontVariation('wght', 510)],
        color: primary,
      ),
      labelMedium: TextStyle(
        fontSize: labelMdSize,
        fontWeight: isLight ? FontWeight.w500 : FontWeight.w400,
        fontVariations: [FontVariation('wght', isLight ? 510 : 410)],
        color: isLight ? slate800 : textMuted,
      ),
      labelSmall: TextStyle(
        fontSize: labelSmSize,
        fontWeight: isLight ? FontWeight.w500 : FontWeight.w400,
        fontVariations: [FontVariation('wght', isLight ? 510 : 410)],
        color: isLight ? slate600 : textMuted,
      ),
    );
  }
}
