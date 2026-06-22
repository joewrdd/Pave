import 'package:flutter/material.dart';

/// Backdrop-blur sigma tokens.
///
/// 5-step perceptual scale for `BackdropFilter` / `ImageFilter.blur`.
/// Pick the step by intensity, not by widget role.
///
/// | Token   | Sigma | Use for                                                |
/// |---------|------:|--------------------------------------------------------|
/// | subtle  |   2.0 | Icon badges, micro overlays, inline glass dots         |
/// | soft    |   4.0 | Inline glass panels, modifier image cards              |
/// | medium  |  10.0 | Bottom sheets, top-bar segments, glass confirm cards   |
/// | heavy   |  14.0 | Floating menus / dense glass surfaces                  |
/// | xHeavy  |  32.0 | Full-screen scroll blur (top-bar fade-under effect)    |
///
/// Add a new step here over a one-off literal — the token is the contract
/// with design.
class AppBlurs extends ThemeExtension<AppBlurs> {
  const AppBlurs({
    this.subtle = 2.0,
    this.soft = 4.0,
    this.medium = 10.0,
    this.heavy = 14.0,
    this.xHeavy = 32.0,
  });

  final double subtle;
  final double soft;
  final double medium;
  final double heavy;
  final double xHeavy;

  @override
  AppBlurs copyWith({
    double? subtle,
    double? soft,
    double? medium,
    double? heavy,
    double? xHeavy,
  }) {
    return AppBlurs(
      subtle: subtle ?? this.subtle,
      soft: soft ?? this.soft,
      medium: medium ?? this.medium,
      heavy: heavy ?? this.heavy,
      xHeavy: xHeavy ?? this.xHeavy,
    );
  }

  @override
  AppBlurs lerp(AppBlurs? other, double t) {
    if (other == null) return this;
    return AppBlurs(
      subtle: _lerp(subtle, other.subtle, t),
      soft: _lerp(soft, other.soft, t),
      medium: _lerp(medium, other.medium, t),
      heavy: _lerp(heavy, other.heavy, t),
      xHeavy: _lerp(xHeavy, other.xHeavy, t),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
