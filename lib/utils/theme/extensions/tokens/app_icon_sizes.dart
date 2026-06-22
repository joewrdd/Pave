import 'package:flutter/material.dart';

import '../../responsive/responsive_tier.dart';

/// Tier-aware icon sizes.
///
/// Values come from the designer's iconography scale. Medium tier matches
/// the Figma baseline; other tiers scale from there.
class AppIconSizes extends ThemeExtension<AppIconSizes> {
  const AppIconSizes({
    required this.xxs,
    required this.xs,
    required this.sm,
    required this.mds,
    required this.md,
    required this.lg,
  });

  final double xxs;
  final double xs;
  final double sm;
  final double mds;
  final double md;
  final double lg;

  factory AppIconSizes.forTier(ResponsiveTier tier) {
    switch (tier) {
      case ResponsiveTier.small:
        return const AppIconSizes(
          xxs: 8,
          xs: 12,
          sm: 16,
          mds: 18,
          md: 22,
          lg: 28,
        );
      case ResponsiveTier.medium:
        return const AppIconSizes(
          xxs: 8,
          xs: 12,
          sm: 16,
          mds: 20,
          md: 24,
          lg: 32,
        );
      case ResponsiveTier.large:
        return const AppIconSizes(
          xxs: 10,
          xs: 14,
          sm: 18,
          mds: 22,
          md: 26,
          lg: 36,
        );
      case ResponsiveTier.miniTablet:
        return const AppIconSizes(
          xxs: 11,
          xs: 15,
          sm: 19,
          mds: 23,
          md: 27,
          lg: 38,
        );
      case ResponsiveTier.tablet:
        return const AppIconSizes(
          xxs: 12,
          xs: 16,
          sm: 20,
          mds: 24,
          md: 28,
          lg: 40,
        );
      case ResponsiveTier.tabletLarge:
        return const AppIconSizes(
          xxs: 14,
          xs: 18,
          sm: 22,
          mds: 26,
          md: 30,
          lg: 44,
        );
    }
  }

  @override
  AppIconSizes copyWith({
    double? xxs,
    double? xs,
    double? sm,
    double? mds,
    double? md,
    double? lg,
  }) {
    return AppIconSizes(
      xxs: xxs ?? this.xxs,
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      mds: mds ?? this.mds,
      md: md ?? this.md,
      lg: lg ?? this.lg,
    );
  }

  @override
  AppIconSizes lerp(AppIconSizes? other, double t) {
    if (other == null) return this;
    return AppIconSizes(
      xxs: _lerp(xxs, other.xxs, t),
      xs: _lerp(xs, other.xs, t),
      sm: _lerp(sm, other.sm, t),
      mds: _lerp(mds, other.mds, t),
      md: _lerp(md, other.md, t),
      lg: _lerp(lg, other.lg, t),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
