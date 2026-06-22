import 'package:flutter/material.dart';

import '../../constants/colors.dart';
import '../responsive/responsive_tier.dart';

/// Product-specific text styles outside Material's [TextTheme].
///
/// **§5 fix vs open_eats:** `navLabel` is now tier-aware (was hardcoded 10px,
/// breaking the tier-aware contract).
///
/// Use this for named, product-specific text styles that don't belong in
/// stock Material slots. The underlying [TextTheme] still owns the core
/// scale; these tokens derive from it so responsive sizing stays
/// centralized.
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({required this.navLabel, required this.regularLabel});

  final TextStyle navLabel;
  final TextStyle regularLabel;

  factory AppTypography.fromTextTheme(
    TextTheme textTheme,
    Brightness brightness,
    ResponsiveTier tier,
  ) {
    final isLight = brightness == Brightness.light;

    final navLabelSize = switch (tier) {
      ResponsiveTier.small => 10.0,
      ResponsiveTier.medium => 10.0,
      ResponsiveTier.large => 11.0,
      ResponsiveTier.miniTablet => 11.5,
      ResponsiveTier.tablet => 12.0,
      ResponsiveTier.tabletLarge => 13.0,
    };

    return AppTypography(
      navLabel: TextStyle(
        fontSize: navLabelSize,
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation('wght', 590)],
        letterSpacing: -0.2,
        height: 1.4,
        color: isLight ? ConstantColors.textPrimary : ConstantColors.textOnDark,
      ),
      regularLabel: textTheme.labelMedium!.copyWith(
        fontWeight: FontWeight.w400,
        fontVariations: const [FontVariation('wght', 410)],
        color: isLight ? ConstantColors.slate500 : ConstantColors.textMuted,
        letterSpacing: 0,
      ),
    );
  }

  @override
  AppTypography copyWith({TextStyle? navLabel, TextStyle? regularLabel}) {
    return AppTypography(
      navLabel: navLabel ?? this.navLabel,
      regularLabel: regularLabel ?? this.regularLabel,
    );
  }

  @override
  AppTypography lerp(ThemeExtension<AppTypography>? other, double t) {
    if (other is! AppTypography) return this;
    return AppTypography(
      navLabel: TextStyle.lerp(navLabel, other.navLabel, t) ?? navLabel,
      regularLabel:
          TextStyle.lerp(regularLabel, other.regularLabel, t) ?? regularLabel,
    );
  }
}
