import 'package:flutter/material.dart';

/// Border-radius tokens.
///
/// **ClickHouse geometry:** sharp. Nothing rounds beyond 8px except the pill —
/// the hard geometry mirrors "database precision". 4px = buttons/badges/small,
/// 8px = cards/containers/sheets, 999 = pill.
class AppRadii extends ThemeExtension<AppRadii> {
  const AppRadii({
    this.xs = 4.0,
    this.sm = 6.0,
    this.md = 8.0,
    this.lg = 8.0,
    this.lgg = 8.0,
    this.xl = 8.0,
    this.xxl = 8.0,
    this.full = 999.0,
    this.button = 999.0, // pill buttons (per design direction)
    this.input = 4.0,
    this.card = 8.0,
    this.bottomSheet = 8.0,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double lgg;
  final double xl;
  final double xxl;
  final double full;

  // Component-specific
  final double button;
  final double input;
  final double card;
  final double bottomSheet;

  // Convenience getters
  BorderRadius get xsBorder => BorderRadius.circular(xs);
  BorderRadius get smBorder => BorderRadius.circular(sm);
  BorderRadius get mdBorder => BorderRadius.circular(md);
  BorderRadius get lgBorder => BorderRadius.circular(lg);
  BorderRadius get lggBorder => BorderRadius.circular(lgg);
  BorderRadius get xlBorder => BorderRadius.circular(xl);
  BorderRadius get xxlBorder => BorderRadius.circular(xxl);
  BorderRadius get fullBorder => BorderRadius.circular(full);
  BorderRadius get buttonBorder => BorderRadius.circular(button);
  BorderRadius get inputBorder => BorderRadius.circular(input);
  BorderRadius get cardBorder => BorderRadius.circular(card);
  BorderRadius get bottomSheetBorder => BorderRadius.circular(bottomSheet);

  @override
  AppRadii copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? lgg,
    double? xl,
    double? xxl,
    double? full,
    double? button,
    double? input,
    double? card,
    double? bottomSheet,
  }) {
    return AppRadii(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      lgg: lgg ?? this.lgg,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
      full: full ?? this.full,
      button: button ?? this.button,
      input: input ?? this.input,
      card: card ?? this.card,
      bottomSheet: bottomSheet ?? this.bottomSheet,
    );
  }

  @override
  AppRadii lerp(AppRadii? other, double t) {
    if (other == null) return this;
    return AppRadii(
      xs: _lerp(xs, other.xs, t),
      sm: _lerp(sm, other.sm, t),
      md: _lerp(md, other.md, t),
      lg: _lerp(lg, other.lg, t),
      lgg: _lerp(lgg, other.lgg, t),
      xl: _lerp(xl, other.xl, t),
      xxl: _lerp(xxl, other.xxl, t),
      full: _lerp(full, other.full, t),
      button: _lerp(button, other.button, t),
      input: _lerp(input, other.input, t),
      card: _lerp(card, other.card, t),
      bottomSheet: _lerp(bottomSheet, other.bottomSheet, t),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
