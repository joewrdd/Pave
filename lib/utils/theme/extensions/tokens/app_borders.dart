import 'package:flutter/material.dart';

/// Border-width tokens.
class AppBorders extends ThemeExtension<AppBorders> {
  const AppBorders({
    this.extraThin = 0.5,
    this.divider = 0.64,
    this.thin = 1.0,
    this.focus = 1.64,
    this.medium = 2.0,
  });

  final double extraThin;
  final double divider;
  final double thin;
  final double focus;
  final double medium;

  @override
  AppBorders copyWith({
    double? extraThin,
    double? divider,
    double? thin,
    double? focus,
    double? medium,
  }) {
    return AppBorders(
      extraThin: extraThin ?? this.extraThin,
      divider: divider ?? this.divider,
      thin: thin ?? this.thin,
      focus: focus ?? this.focus,
      medium: medium ?? this.medium,
    );
  }

  @override
  AppBorders lerp(AppBorders? other, double t) {
    if (other == null) return this;
    return AppBorders(
      extraThin: _lerp(extraThin, other.extraThin, t),
      divider: _lerp(divider, other.divider, t),
      thin: _lerp(thin, other.thin, t),
      focus: _lerp(focus, other.focus, t),
      medium: _lerp(medium, other.medium, t),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
