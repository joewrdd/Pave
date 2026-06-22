import 'package:flutter/material.dart';

import '../../responsive/responsive_tier.dart';

/// Interactive-component dimensions, tier-aware.
///
/// Widgets read these via `context.componentSizes.X` for buttons, inputs,
/// chips, and icon-button targets.
class AppComponentSizes extends ThemeExtension<AppComponentSizes> {
  const AppComponentSizes({
    required this.buttonHeightSm,
    required this.buttonHeightSmd,
    required this.buttonHeightMd,
    required this.buttonHeightLg,
    required this.inputHeight,
    required this.chipHeight,
    required this.iconButtonSizeXs,
    required this.iconButtonSizeSm,
    required this.iconButtonSize,
    required this.iconButtonSizeLg,
    required this.bottomNavHeight,
  });

  final double buttonHeightSm;
  final double buttonHeightSmd;
  final double buttonHeightMd;
  final double buttonHeightLg;
  final double inputHeight;
  final double chipHeight;

  /// Action Circle XS — compact icon tiles (38 dp baseline).
  final double iconButtonSizeXs;

  /// Action Circle SM — overlay actions on images (42 dp baseline).
  final double iconButtonSizeSm;

  /// Action Circle MD — default back / close / navigation (46 dp baseline).
  final double iconButtonSize;

  /// Action Circle LG — floating emphasis actions (52 dp baseline).
  final double iconButtonSizeLg;

  /// Total height of the bottom navigation bar.
  final double bottomNavHeight;

  factory AppComponentSizes.forTier(ResponsiveTier tier) {
    switch (tier) {
      case ResponsiveTier.small:
        return const AppComponentSizes(
          buttonHeightSm: 38,
          buttonHeightSmd: 40,
          buttonHeightMd: 44,
          buttonHeightLg: 52,
          inputHeight: 48,
          chipHeight: 34,
          iconButtonSizeXs: 36,
          iconButtonSizeSm: 40,
          iconButtonSize: 44,
          iconButtonSizeLg: 50,
          bottomNavHeight: 64,
        );
      case ResponsiveTier.medium:
        return const AppComponentSizes(
          buttonHeightSm: 42,
          buttonHeightSmd: 44,
          buttonHeightMd: 48,
          buttonHeightLg: 56,
          inputHeight: 52,
          chipHeight: 36,
          iconButtonSizeXs: 38,
          iconButtonSizeSm: 42,
          iconButtonSize: 46,
          iconButtonSizeLg: 52,
          bottomNavHeight: 64,
        );
      case ResponsiveTier.large:
        return const AppComponentSizes(
          buttonHeightSm: 44,
          buttonHeightSmd: 46,
          buttonHeightMd: 50,
          buttonHeightLg: 58,
          inputHeight: 54,
          chipHeight: 38,
          iconButtonSizeXs: 40,
          iconButtonSizeSm: 46,
          iconButtonSize: 52,
          iconButtonSizeLg: 54,
          bottomNavHeight: 64,
        );
      case ResponsiveTier.miniTablet:
        return const AppComponentSizes(
          buttonHeightSm: 46,
          buttonHeightSmd: 47,
          buttonHeightMd: 52,
          buttonHeightLg: 60,
          inputHeight: 56,
          chipHeight: 40,
          iconButtonSizeXs: 41,
          iconButtonSizeSm: 48,
          iconButtonSize: 54,
          iconButtonSizeLg: 56,
          bottomNavHeight: 64,
        );
      case ResponsiveTier.tablet:
        return const AppComponentSizes(
          buttonHeightSm: 48,
          buttonHeightSmd: 48,
          buttonHeightMd: 54,
          buttonHeightLg: 62,
          inputHeight: 58,
          chipHeight: 42,
          iconButtonSizeXs: 42,
          iconButtonSizeSm: 50,
          iconButtonSize: 56,
          iconButtonSizeLg: 58,
          bottomNavHeight: 64,
        );
      case ResponsiveTier.tabletLarge:
        return const AppComponentSizes(
          buttonHeightSm: 50,
          buttonHeightSmd: 52,
          buttonHeightMd: 58,
          buttonHeightLg: 66,
          inputHeight: 62,
          chipHeight: 46,
          iconButtonSizeXs: 44,
          iconButtonSizeSm: 54,
          iconButtonSize: 60,
          iconButtonSizeLg: 62,
          bottomNavHeight: 64,
        );
    }
  }

  @override
  AppComponentSizes copyWith({
    double? buttonHeightSm,
    double? buttonHeightSmd,
    double? buttonHeightMd,
    double? buttonHeightLg,
    double? inputHeight,
    double? chipHeight,
    double? iconButtonSizeXs,
    double? iconButtonSizeSm,
    double? iconButtonSize,
    double? iconButtonSizeLg,
    double? bottomNavHeight,
  }) {
    return AppComponentSizes(
      buttonHeightSm: buttonHeightSm ?? this.buttonHeightSm,
      buttonHeightSmd: buttonHeightSmd ?? this.buttonHeightSmd,
      buttonHeightMd: buttonHeightMd ?? this.buttonHeightMd,
      buttonHeightLg: buttonHeightLg ?? this.buttonHeightLg,
      inputHeight: inputHeight ?? this.inputHeight,
      chipHeight: chipHeight ?? this.chipHeight,
      iconButtonSizeXs: iconButtonSizeXs ?? this.iconButtonSizeXs,
      iconButtonSizeSm: iconButtonSizeSm ?? this.iconButtonSizeSm,
      iconButtonSize: iconButtonSize ?? this.iconButtonSize,
      iconButtonSizeLg: iconButtonSizeLg ?? this.iconButtonSizeLg,
      bottomNavHeight: bottomNavHeight ?? this.bottomNavHeight,
    );
  }

  @override
  AppComponentSizes lerp(AppComponentSizes? other, double t) {
    if (other == null) return this;
    return AppComponentSizes(
      buttonHeightSm: _lerp(buttonHeightSm, other.buttonHeightSm, t),
      buttonHeightSmd: _lerp(buttonHeightSmd, other.buttonHeightSmd, t),
      buttonHeightMd: _lerp(buttonHeightMd, other.buttonHeightMd, t),
      buttonHeightLg: _lerp(buttonHeightLg, other.buttonHeightLg, t),
      inputHeight: _lerp(inputHeight, other.inputHeight, t),
      chipHeight: _lerp(chipHeight, other.chipHeight, t),
      iconButtonSizeXs: _lerp(iconButtonSizeXs, other.iconButtonSizeXs, t),
      iconButtonSizeSm: _lerp(iconButtonSizeSm, other.iconButtonSizeSm, t),
      iconButtonSize: _lerp(iconButtonSize, other.iconButtonSize, t),
      iconButtonSizeLg: _lerp(iconButtonSizeLg, other.iconButtonSizeLg, t),
      bottomNavHeight: _lerp(bottomNavHeight, other.bottomNavHeight, t),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
