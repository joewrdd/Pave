import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Motion-duration tokens.
class AppMotion extends ThemeExtension<AppMotion> {
  const AppMotion({
    this.fast = const Duration(milliseconds: 120),
    this.normal = const Duration(milliseconds: 200),
    this.medium = const Duration(milliseconds: 240),
    this.slow = const Duration(milliseconds: 300),
    this.extraSlow = const Duration(milliseconds: 400),
  });

  final Duration fast;
  final Duration normal;
  final Duration medium;
  final Duration slow;
  final Duration extraSlow;

  @override
  AppMotion copyWith({
    Duration? fast,
    Duration? normal,
    Duration? medium,
    Duration? slow,
    Duration? extraSlow,
  }) {
    return AppMotion(
      fast: fast ?? this.fast,
      normal: normal ?? this.normal,
      medium: medium ?? this.medium,
      slow: slow ?? this.slow,
      extraSlow: extraSlow ?? this.extraSlow,
    );
  }

  @override
  AppMotion lerp(AppMotion? other, double t) {
    if (other == null) return this;
    return AppMotion(
      fast: _lerp(fast, other.fast, t),
      normal: _lerp(normal, other.normal, t),
      medium: _lerp(medium, other.medium, t),
      slow: _lerp(slow, other.slow, t),
      extraSlow: _lerp(extraSlow, other.extraSlow, t),
    );
  }

  static Duration _lerp(Duration a, Duration b, double t) {
    final lerped = lerpDouble(
      a.inMicroseconds.toDouble(),
      b.inMicroseconds.toDouble(),
      t,
    );
    return Duration(microseconds: (lerped ?? 0).round());
  }
}
