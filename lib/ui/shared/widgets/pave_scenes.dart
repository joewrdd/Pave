import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';
import 'package:pave/utils/theme/extensions/tokens/app_gradients.dart';

/// Concentric neon energy rings that slowly rotate and pulse — a decorative AI
/// element for heroes, the assistant, and recommendation reveals.
class PaveEnergyRing extends StatefulWidget {
  const PaveEnergyRing({
    super.key,
    this.size = 200,
    this.color,
    this.rings = 3,
  });

  final double size;
  final Color? color;
  final int rings;

  @override
  State<PaveEnergyRing> createState() => _PaveEnergyRingState();
}

class _PaveEnergyRingState extends State<PaveEnergyRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _c.stop();
      _c.value = 0;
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
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          painter: _EnergyRingPainter(
            t: _c.value,
            color: widget.color ?? ConstantColors.neonVolt,
            rings: widget.rings,
          ),
        ),
      ),
    );
  }
}

class _EnergyRingPainter extends CustomPainter {
  _EnergyRingPainter({required this.t, required this.color, required this.rings});
  final double t;
  final Color color;
  final int rings;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final maxR = size.width / 2;
    for (var i = 0; i < rings; i++) {
      final f = (i + 1) / rings;
      final r = maxR * f;
      final pulse = 0.5 + 0.5 * math.sin(t * 2 * math.pi + i);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = color.withValues(alpha: 0.18 + 0.32 * pulse)
        ..strokeCap = StrokeCap.round;
      // dashed arc rotating in alternating directions
      final dir = i.isEven ? 1 : -1;
      final start = t * 2 * math.pi * dir + i;
      const segments = 5;
      for (var s = 0; s < segments; s++) {
        final a0 = start + s * (2 * math.pi / segments);
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: r),
          a0,
          (2 * math.pi / segments) * 0.6,
          false,
          paint,
        );
      }
      // node travelling the ring
      final na = start * 1.3;
      final np = c + Offset(math.cos(na), math.sin(na)) * r;
      canvas.drawCircle(np, 2.2, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_EnergyRingPainter old) => true;
}

/// Drifting neon/teal particles — ambient AI energy behind heroes and the
/// chat empty state. Deterministic (index-seeded), no RNG.
class PaveParticleField extends StatefulWidget {
  const PaveParticleField({
    super.key,
    this.count = 18,
    this.color,
  });

  final int count;
  final Color? color;

  @override
  State<PaveParticleField> createState() => _PaveParticleFieldState();
}

class _PaveParticleFieldState extends State<PaveParticleField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _c.stop();
      _c.value = 0;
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
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => CustomPaint(
        painter: _ParticlePainter(
          t: _c.value,
          count: widget.count,
          color: widget.color ?? ConstantColors.neonVolt,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter({required this.t, required this.count, required this.color});
  final double t;
  final int count;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < count; i++) {
      // index-seeded pseudo-random position + drift
      final sx = _frac(math.sin(i * 12.9898) * 43758.5453);
      final sy = _frac(math.sin(i * 78.233) * 12543.123);
      final speed = 0.3 + sx * 0.7;
      final y = (sy - (t * speed)) % 1.0;
      final x = (sx + 0.04 * math.sin(t * 2 * math.pi + i)) % 1.0;
      final twinkle = 0.3 + 0.7 * (0.5 + 0.5 * math.sin(t * 2 * math.pi * 2 + i));
      final pos = Offset(x * size.width, y * size.height);
      final c = (i % 4 == 0) ? AppGradients.bloomTeal : color;
      canvas.drawCircle(
        pos,
        0.8 + 1.6 * sx,
        Paint()
          ..color = c.withValues(alpha: 0.5 * twinkle)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.6),
      );
    }
  }

  double _frac(double v) => v - v.floorToDouble();

  @override
  bool shouldRepaint(_ParticlePainter old) => true;
}
