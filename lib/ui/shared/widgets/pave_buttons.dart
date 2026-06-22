import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// The three ClickHouse CTA treatments.
enum PaveButtonVariant {
  /// Neon-volt fill, black label — the eye-catching primary CTA.
  neon,

  /// Forest-green fill, white label — "Get Started" conversion button.
  forest,

  /// Transparent, olive-tinted border, white label — secondary action.
  ghost,
}

/// A sharp ClickHouse button. Black text on neon, white on forest, outlined
/// ghost. Press handled by [PavePressable]; loading swaps the label for a
/// neat progress dot row.
class PaveButton extends StatelessWidget {
  const PaveButton({
    super.key,
    required this.label,
    required this.onTap,
    this.variant = PaveButtonVariant.neon,
    this.leading,
    this.expand = false,
    this.loading = false,
    this.glow = false,
  });

  const PaveButton.neon({
    super.key,
    required this.label,
    required this.onTap,
    this.leading,
    this.expand = false,
    this.loading = false,
    this.glow = true,
  }) : variant = PaveButtonVariant.neon;

  const PaveButton.forest({
    super.key,
    required this.label,
    required this.onTap,
    this.leading,
    this.expand = false,
    this.loading = false,
    this.glow = false,
  }) : variant = PaveButtonVariant.forest;

  const PaveButton.ghost({
    super.key,
    required this.label,
    required this.onTap,
    this.leading,
    this.expand = false,
    this.loading = false,
    this.glow = false,
  }) : variant = PaveButtonVariant.ghost;

  final String label;
  final VoidCallback? onTap;
  final PaveButtonVariant variant;
  final Widget? leading;
  final bool expand;
  final bool loading;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !loading;
    final (bg, fg, border) = switch (variant) {
      PaveButtonVariant.neon => (
          ConstantColors.neonVolt,
          ConstantColors.chBlack,
          ConstantColors.neonVolt,
        ),
      PaveButtonVariant.forest => (
          ConstantColors.forestGreen,
          context.appColors.neutralWhite,
          ConstantColors.chBlack,
        ),
      PaveButtonVariant.ghost => (
          Colors.transparent,
          context.appColors.neutralWhite,
          ConstantColors.borderOlive,
        ),
    };

    final content = Padding(
      padding: EdgeInsets.symmetric(
        vertical: context.spacing.mds,
        horizontal: context.spacing.lg,
      ),
      child: Row(
        // Keep the same width whether loading or not — the loading state swaps
        // the LABEL for the dots, it must not shrink the button.
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: loading
            ? [_LoadingDots(color: fg)]
            : [
                if (leading != null) ...[
                  leading!,
                  SizedBox(width: context.spacing.sm),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.labelLarge?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                      fontVariations: const [FontVariation('wght', 700)],
                    ),
                  ),
                ),
              ],
      ),
    );

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: PavePressable(
        enabled: enabled,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.radii.button),
            boxShadow: glow && enabled ? context.glows.neonSoft : null,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(context.radii.button),
              border: Border.all(color: border, width: context.borders.thin),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

class _LoadingDots extends StatefulWidget {
  const _LoadingDots({required this.color});
  final Color color;

  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.textStyles.labelLarge?.fontSize ?? 16,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final v = (_c.value + i / 3) % 1.0;
            final o = 0.3 + 0.7 * (0.5 + 0.5 * math.sin(v * 2 * math.pi));
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Opacity(
                opacity: o.clamp(0.3, 1.0),
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: widget.color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
