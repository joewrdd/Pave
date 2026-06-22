import 'package:flutter/material.dart';

/// Opacity tokens — semantic ladder from hairline to strong.
class AppOpacity extends ThemeExtension<AppOpacity> {
  const AppOpacity({
    this.hairline = 0.06,
    this.veryFaint = 0.1,
    this.faint = 0.12,
    this.soft = 0.2,
    this.overlay = 0.25,
    this.scrim = 0.4,
    this.disabled = 0.5,
    this.barrierDim = 0.5,
    this.muted = 0.6,
    this.glass = 0.64,
    this.glassStrong = 0.72,
    this.subtle = 0.8,
    this.strong = 0.9,
  });

  final double hairline;
  final double veryFaint;
  final double faint;
  final double soft;
  final double overlay;
  final double scrim;
  final double disabled;
  final double barrierDim;
  final double muted;
  final double glass;
  final double glassStrong;
  final double subtle;
  final double strong;

  @override
  AppOpacity copyWith({
    double? hairline,
    double? veryFaint,
    double? faint,
    double? soft,
    double? overlay,
    double? scrim,
    double? disabled,
    double? barrierDim,
    double? muted,
    double? glass,
    double? glassStrong,
    double? subtle,
    double? strong,
  }) {
    return AppOpacity(
      hairline: hairline ?? this.hairline,
      veryFaint: veryFaint ?? this.veryFaint,
      faint: faint ?? this.faint,
      soft: soft ?? this.soft,
      overlay: overlay ?? this.overlay,
      scrim: scrim ?? this.scrim,
      disabled: disabled ?? this.disabled,
      barrierDim: barrierDim ?? this.barrierDim,
      muted: muted ?? this.muted,
      glass: glass ?? this.glass,
      glassStrong: glassStrong ?? this.glassStrong,
      subtle: subtle ?? this.subtle,
      strong: strong ?? this.strong,
    );
  }

  @override
  AppOpacity lerp(AppOpacity? other, double t) {
    if (other == null) return this;
    return AppOpacity(
      hairline: _lerp(hairline, other.hairline, t),
      veryFaint: _lerp(veryFaint, other.veryFaint, t),
      faint: _lerp(faint, other.faint, t),
      soft: _lerp(soft, other.soft, t),
      overlay: _lerp(overlay, other.overlay, t),
      scrim: _lerp(scrim, other.scrim, t),
      disabled: _lerp(disabled, other.disabled, t),
      barrierDim: _lerp(barrierDim, other.barrierDim, t),
      muted: _lerp(muted, other.muted, t),
      glass: _lerp(glass, other.glass, t),
      glassStrong: _lerp(glassStrong, other.glassStrong, t),
      subtle: _lerp(subtle, other.subtle, t),
      strong: _lerp(strong, other.strong, t),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
