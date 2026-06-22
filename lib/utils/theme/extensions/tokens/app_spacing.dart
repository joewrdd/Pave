import 'package:flutter/material.dart';

/// Spacing tokens.
///
/// Default values are tuned for phone tiers. Tablet tiers override via
/// [ResponsiveSpacingBuilder] in `responsive/responsive_spacing.dart`.
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xxs = 2.0,
    this.xs = 4.0,
    this.sm = 8.0,
    this.smd = 10.0,
    this.base = 12.0,
    this.mds = 14.0,
    this.md = 16.0,
    this.mdd = 20.0,
    this.lg = 24.0,
    this.lgg = 28.0,
    this.xl = 32.0,
    this.xxl = 40.0,
    this.textField = 18.0,
    this.screenPadding = 16.0,
  });

  final double xxs;
  final double xs;
  final double sm;
  final double smd;
  final double base;
  final double mds;
  final double md;
  final double mdd;
  final double lg;
  final double lgg;
  final double xl;
  final double xxl;
  final double textField;

  /// Outer page-edge gutter — 6-tier-aware. Use ONLY at the screen body
  /// level (Scaffold body, top bars, floating CTAs). Read via
  /// `context.screenPadding` rather than `context.spacing.screenPadding`.
  final double screenPadding;

  @override
  AppSpacing copyWith({
    double? xxs,
    double? xs,
    double? sm,
    double? smd,
    double? base,
    double? mds,
    double? md,
    double? mdd,
    double? lg,
    double? lgg,
    double? xl,
    double? xxl,
    double? textField,
    double? screenPadding,
  }) {
    return AppSpacing(
      xxs: xxs ?? this.xxs,
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      smd: smd ?? this.smd,
      base: base ?? this.base,
      mds: mds ?? this.mds,
      md: md ?? this.md,
      mdd: mdd ?? this.mdd,
      lg: lg ?? this.lg,
      lgg: lgg ?? this.lgg,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
      textField: textField ?? this.textField,
      screenPadding: screenPadding ?? this.screenPadding,
    );
  }

  @override
  AppSpacing lerp(AppSpacing? other, double t) {
    if (other == null) return this;
    return AppSpacing(
      xxs: _lerp(xxs, other.xxs, t),
      xs: _lerp(xs, other.xs, t),
      sm: _lerp(sm, other.sm, t),
      smd: _lerp(smd, other.smd, t),
      base: _lerp(base, other.base, t),
      mds: _lerp(mds, other.mds, t),
      md: _lerp(md, other.md, t),
      mdd: _lerp(mdd, other.mdd, t),
      lg: _lerp(lg, other.lg, t),
      lgg: _lerp(lgg, other.lgg, t),
      xl: _lerp(xl, other.xl, t),
      xxl: _lerp(xxl, other.xxl, t),
      textField: _lerp(textField, other.textField, t),
      screenPadding: _lerp(screenPadding, other.screenPadding, t),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
