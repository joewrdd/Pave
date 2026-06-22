import 'package:flutter/material.dart';

import 'package:pave/utils/constants/colors.dart';

/// Gradient tokens for the **expressive bloom** surfaces only.
///
/// ClickHouse's structural UI is strict mono (black + neon + forest + gray),
/// but the AI/emotional layer is allowed to bloom into multi-hue gradients over
/// black: the assistant aura, AI reply glow, onboarding & discover heroes, and
/// the chat composer. The multi-hue "bloom" palette is declared here and
/// **nowhere else** — never use these as a background for body content where it
/// would hurt text contrast.
class AppGradients extends ThemeExtension<AppGradients> {
  const AppGradients({
    required this.aiAura,
    required this.aiReply,
    required this.heroBloom,
    required this.composerGlow,
  });

  /// Radial halo behind the assistant avatar (neon → teal → violet → clear).
  final Gradient aiAura;

  /// Fill for AI reply bubbles — near-black with a faint neon wash.
  final Gradient aiReply;

  /// Onboarding / Discover hero wash — multi-hue bloom over black.
  final Gradient heroBloom;

  /// Glow behind the chat composer input.
  final Gradient composerGlow;

  // ── Bloom palette (neon-adjacent + AI-energy hues) — gradients only ──
  static const Color bloomLime = Color(0xFFB6FF3C);
  static const Color bloomTeal = Color(0xFF19E3B1);
  static const Color bloomViolet = Color(0xFF8B5CF6);
  static const Color bloomMagenta = Color(0xFFE879F9);
  static const Color bloomCyan = Color(0xFF38E1FF);

  static AppGradients get dark => AppGradients(
        aiAura: RadialGradient(
          colors: [
            ConstantColors.neonVolt.withValues(alpha: 0.55),
            bloomTeal.withValues(alpha: 0.30),
            bloomViolet.withValues(alpha: 0.18),
            Colors.transparent,
          ],
          stops: const [0.0, 0.40, 0.70, 1.0],
        ),
        aiReply: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ConstantColors.chElevated,
            ConstantColors.neonVolt.withValues(alpha: 0.06),
          ],
        ),
        heroBloom: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ConstantColors.chBlack,
            bloomViolet.withValues(alpha: 0.22),
            ConstantColors.neonVolt.withValues(alpha: 0.16),
            ConstantColors.chBlack,
          ],
          stops: const [0.0, 0.35, 0.65, 1.0],
        ),
        composerGlow: LinearGradient(
          colors: [
            ConstantColors.neonVolt.withValues(alpha: 0.14),
            bloomCyan.withValues(alpha: 0.10),
          ],
        ),
      );

  // Dark-only product; light returns the same (parked).
  static AppGradients get light => dark;

  /// Data-driven mood / genre bloom from a seed color. A helper (not a token
  /// field) so moods stay data-driven while still flowing through this table.
  static Gradient meshBloom(Color seed) => RadialGradient(
        colors: [
          seed.withValues(alpha: 0.45),
          seed.withValues(alpha: 0.12),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      );

  @override
  AppGradients copyWith({
    Gradient? aiAura,
    Gradient? aiReply,
    Gradient? heroBloom,
    Gradient? composerGlow,
  }) =>
      AppGradients(
        aiAura: aiAura ?? this.aiAura,
        aiReply: aiReply ?? this.aiReply,
        heroBloom: heroBloom ?? this.heroBloom,
        composerGlow: composerGlow ?? this.composerGlow,
      );

  @override
  AppGradients lerp(ThemeExtension<AppGradients>? other, double t) {
    if (other is! AppGradients) return this;
    return AppGradients(
      aiAura: Gradient.lerp(aiAura, other.aiAura, t) ?? aiAura,
      aiReply: Gradient.lerp(aiReply, other.aiReply, t) ?? aiReply,
      heroBloom: Gradient.lerp(heroBloom, other.heroBloom, t) ?? heroBloom,
      composerGlow:
          Gradient.lerp(composerGlow, other.composerGlow, t) ?? composerGlow,
    );
  }
}
