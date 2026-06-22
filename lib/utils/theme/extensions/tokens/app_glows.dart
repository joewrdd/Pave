import 'package:flutter/material.dart';

import 'package:pave/config/brands/active_brand.dart';

/// Glow tokens — neon-volt / forest energy halos for selected, active, and
/// "alive" surfaces.
///
/// ClickHouse's primary depth mechanism is the charcoal border, not soft
/// shadow. These glows are reserved for the **expressive** layer: selected /
/// featured cards (Level 5 "neon highlight"), the assistant aura, energy
/// fields, and recommendation moments. Never use them as ambient elevation on
/// ordinary content surfaces.
class AppGlows extends ThemeExtension<AppGlows> {
  const AppGlows({
    required this.neon,
    required this.neonSoft,
    required this.forest,
  });

  /// Strong neon-volt halo — selected/featured cards, energy moments.
  final List<BoxShadow> neon;

  /// Subtle neon-volt halo — hover / active hints.
  final List<BoxShadow> neonSoft;

  /// Forest-green halo — secondary emphasis.
  final List<BoxShadow> forest;

  static List<BoxShadow> _halo(
    Color c, {
    double blur = 24,
    double spread = 0,
    double opacity = 0.45,
  }) =>
      [
        BoxShadow(
          color: c.withValues(alpha: opacity),
          blurRadius: blur,
          spreadRadius: spread,
        ),
      ];

  // Refined / clean: tighter, lower-opacity halos. Depth comes mostly from the
  // charcoal border; the glow is a quiet accent, not a flare.
  static AppGlows get dark => AppGlows(
        neon: _halo(activeBrand.primary, blur: 18, opacity: 0.30),
        neonSoft: _halo(activeBrand.primary, blur: 10, opacity: 0.14),
        forest: _halo(activeBrand.primaryLight, blur: 16, opacity: 0.28),
      );

  // Dark-only product; light returns the same stack (parked).
  static AppGlows get light => dark;

  @override
  AppGlows copyWith({
    List<BoxShadow>? neon,
    List<BoxShadow>? neonSoft,
    List<BoxShadow>? forest,
  }) =>
      AppGlows(
        neon: neon ?? this.neon,
        neonSoft: neonSoft ?? this.neonSoft,
        forest: forest ?? this.forest,
      );

  @override
  AppGlows lerp(ThemeExtension<AppGlows>? other, double t) {
    if (other is! AppGlows) return this;
    return AppGlows(
      neon: BoxShadow.lerpList(neon, other.neon, t) ?? neon,
      neonSoft: BoxShadow.lerpList(neonSoft, other.neonSoft, t) ?? neonSoft,
      forest: BoxShadow.lerpList(forest, other.forest, t) ?? forest,
    );
  }
}
