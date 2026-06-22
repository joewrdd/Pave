import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Glassmorphic surface — `BackdropFilter` blur + translucent fill + charcoal
/// border, all token-driven. The optional neon glow renders OUTSIDE the clip so
/// it reads as a halo, not a clipped inner shadow.
class PaveGlassCard extends StatelessWidget {
  const PaveGlassCard({
    super.key,
    required this.child,
    this.padding,
    this.radius,
    this.blurSigma,
    this.gradient,
    this.color,
    this.glow = false,
    this.border = true,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? radius;
  final double? blurSigma;
  final Gradient? gradient;
  final Color? color;
  final bool glow;
  final bool border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = radius ?? context.radii.card;
    final sigma = blurSigma ?? context.blurs.soft;

    Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: Container(
          padding: padding ?? EdgeInsets.all(context.spacing.md),
          decoration: BoxDecoration(
            color: color ?? context.appColors.glassDark,
            gradient: gradient,
            borderRadius: BorderRadius.circular(r),
            border: border
                ? Border.all(
                    color: context.appColors.borderDefault,
                    width: context.borders.thin,
                  )
                : null,
          ),
          child: child,
        ),
      ),
    );

    if (glow) {
      card = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r),
          boxShadow: context.glows.neonSoft,
        ),
        child: card,
      );
    }

    if (onTap != null) {
      card = PavePressable(onTap: onTap, child: card);
    }
    return card;
  }
}

/// Pure-black canvas with an optional expressive bloom wash. Use `variant` to
/// pick the gradient; bloom variants are reserved for AI/onboarding/discover
/// heroes (never behind dense body text).
enum PaveBackgroundVariant { plain, hero, composer }

class PaveGradientBackground extends StatelessWidget {
  const PaveGradientBackground({
    super.key,
    required this.child,
    this.variant = PaveBackgroundVariant.plain,
    this.gradient,
  });

  final Widget child;
  final PaveBackgroundVariant variant;

  /// Explicit override; wins over [variant].
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final g = gradient ??
        switch (variant) {
          PaveBackgroundVariant.plain => null,
          PaveBackgroundVariant.hero => context.gradients.heroBloom,
          PaveBackgroundVariant.composer => context.gradients.composerGlow,
        };
    // Always paint an opaque black base FIRST, then the (often translucent)
    // bloom on top. BoxDecoration ignores `color` when `gradient` is set, so a
    // single decoration would composite the bloom over nothing — washing out.
    return ColoredBox(
      color: context.appColors.surfaceContainer,
      child: g == null
          ? child
          : DecoratedBox(
              decoration: BoxDecoration(gradient: g),
              child: child,
            ),
    );
  }
}
