import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/tokens/app_gradients.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// A magical floating 3-book stack carrying the Pave mark — center book in
/// front, two fanned behind. Gentle parallax bob + neon aura so it feels alive,
/// like stepping inside the app. Used as the Getting-Started hero.
class PaveBookStack extends StatefulWidget {
  const PaveBookStack({super.key, this.height = 280});

  final double height;

  @override
  State<PaveBookStack> createState() => _PaveBookStackState();
}

class _PaveBookStackState extends State<PaveBookStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _c.stop();
      _c.value = 0.5;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height;
    final coverH = h * 0.82;
    final coverW = coverH * 0.68;

    return SizedBox(
      height: h,
      width: h * 1.25,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value * 2 * math.pi;
          double bob(double phase) => math.sin(t + phase) * 6;

          return Stack(
            alignment: Alignment.center,
            children: [
              // Aura bloom
              _Aura(scale: 1 + 0.04 * math.sin(t)),
              // Left book (behind)
              Transform.translate(
                offset: Offset(-coverW * 0.62, bob(0.6) + 10),
                child: Transform.rotate(
                  angle: -0.20,
                  child: _Cover(
                    width: coverW * 0.86,
                    height: coverH * 0.86,
                    featured: false,
                  ),
                ),
              ),
              // Right book (behind)
              Transform.translate(
                offset: Offset(coverW * 0.62, bob(1.4) + 10),
                child: Transform.rotate(
                  angle: 0.20,
                  child: _Cover(
                    width: coverW * 0.86,
                    height: coverH * 0.86,
                    featured: false,
                  ),
                ),
              ),
              // Center book (front)
              Transform.translate(
                offset: Offset(0, bob(0)),
                child: _Cover(width: coverW, height: coverH, featured: true),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Aura extends StatelessWidget {
  const _Aura({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: Container(
        width: 240,
        height: 240,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              ConstantColors.neonVolt.withValues(alpha: 0.22),
              AppGradients.bloomViolet.withValues(alpha: 0.12),
              Colors.transparent,
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({
    required this.width,
    required this.height,
    required this.featured,
  });

  final double width;
  final double height;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.radii.card);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: featured ? context.glows.neon : context.glows.neonSoft,
      ),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ConstantColors.chElevated, ConstantColors.chBlack],
          ),
          border: Border.all(
            color: featured
                ? ConstantColors.neonVolt
                : context.appColors.borderDefault,
            width: featured ? context.borders.focus : context.borders.thin,
          ),
        ),
        child: Stack(
          children: [
            // Spine
            Positioned(
              left: 7,
              top: 10,
              bottom: 10,
              child: Container(
                width: 2,
                decoration: BoxDecoration(
                  color: ConstantColors.neonVolt.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Mark + wordmark
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PaveIcon(
                    PaveIconShape.aiMark,
                    size: width * 0.34,
                    active: true,
                    glow: true,
                    style: PaveIconStyle.duotoneGlow,
                  ),
                  SizedBox(height: context.spacing.sm),
                  Text(
                    'PAVE',
                    style: context.textStyles.labelMedium?.copyWith(
                      color: ConstantColors.neonVolt,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
