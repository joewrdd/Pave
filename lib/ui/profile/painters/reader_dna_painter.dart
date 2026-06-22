import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:pave/utils/constants/colors.dart';

/// Draws a reader's one-of-a-kind taste signature: a radial neon bloom whose
/// strands, lengths, and orbiting nodes are derived deterministically from a
/// seed (so it's unique per reader and reproducible), tinted by their dominant
/// facet colors. [resolve] (0..1) controls how richly it has formed; [t] is a
/// slow animation phase for breathing/rotation.
class ReaderDnaPainter extends CustomPainter {
  ReaderDnaPainter({
    required this.seed,
    required this.colors,
    required this.resolve,
    required this.t,
  });

  final int seed;
  final List<Color> colors;
  final double resolve;
  final double t;

  static const int _maxStrands = 14;

  // Deterministic fract-noise in 0..1 from the seed and an index.
  double _noise(int i) {
    final x = math.sin(seed * 0.000131 + i * 12.9898) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final base = colors.isEmpty ? const [ConstantColors.neonVolt] : colors;

    // Breathing rotation.
    final spin = t * 2 * math.pi * 0.04;
    final breathe = 0.5 + 0.5 * math.sin(t * 2 * math.pi);

    // Soft aura wash.
    final aura = Paint()
      ..shader = RadialGradient(
        colors: [
          base.first.withValues(alpha: 0.30 * (0.4 + 0.6 * resolve)),
          base.first.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, aura);

    final strandCount =
        (_maxStrands * (0.35 + 0.65 * resolve)).round().clamp(4, _maxStrands);

    for (var i = 0; i < strandCount; i++) {
      final a = _noise(i * 3);
      final b = _noise(i * 3 + 1);
      final c = _noise(i * 3 + 2);

      final angle = (i / strandCount) * 2 * math.pi + (a - 0.5) * 0.6 + spin;
      final len = radius * (0.45 + 0.5 * b);
      final color = base[i % base.length];

      final inner = center + Offset(math.cos(angle), math.sin(angle)) * radius * 0.12;
      final tip = center + Offset(math.cos(angle), math.sin(angle)) * len;

      // Outer glow stroke + bright core line.
      final glow = Paint()
        ..color = color.withValues(alpha: 0.18 * (0.4 + 0.6 * resolve))
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawLine(inner, tip, glow);

      final core = Paint()
        ..color = color.withValues(alpha: 0.55 * (0.4 + 0.6 * resolve))
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(inner, tip, core);

      // Orbiting node at the tip, gently pulsing.
      final nodeR = (1.6 + 2.8 * c) * (0.7 + 0.3 * breathe);
      final nodeGlow = Paint()
        ..color = color.withValues(alpha: 0.5 * resolve)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(tip, nodeR * 1.8, nodeGlow);
      canvas.drawCircle(
        tip,
        nodeR,
        Paint()..color = color.withValues(alpha: 0.9),
      );
    }

    // Inner rosette — a small 6-petal neural bloom for texture near the core.
    final petalColor = base.first;
    for (var i = 0; i < 6; i++) {
      final ang = (i / 6) * 2 * math.pi - spin * 1.5;
      final pr = radius * 0.22 * (0.8 + 0.2 * breathe);
      final mid = center + Offset(math.cos(ang), math.sin(ang)) * pr;
      final left = center +
          Offset(math.cos(ang - 0.45), math.sin(ang - 0.45)) * pr * 0.55;
      final right = center +
          Offset(math.cos(ang + 0.45), math.sin(ang + 0.45)) * pr * 0.55;
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..quadraticBezierTo(left.dx, left.dy, mid.dx, mid.dy)
        ..quadraticBezierTo(right.dx, right.dy, center.dx, center.dy);
      canvas.drawPath(
        path,
        Paint()
          ..color = petalColor.withValues(alpha: 0.14 * (0.4 + 0.6 * resolve))
          ..style = PaintingStyle.fill,
      );
    }

    // Central energy node.
    final coreGlow = Paint()
      ..color = ConstantColors.neonVolt.withValues(alpha: 0.55)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 + 4 * breathe);
    canvas.drawCircle(center, radius * 0.10, coreGlow);
    canvas.drawCircle(
      center,
      radius * 0.05 * (0.85 + 0.15 * breathe),
      Paint()..color = ConstantColors.neonVolt,
    );
    canvas.drawCircle(
      center,
      radius * 0.022,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(ReaderDnaPainter old) =>
      old.t != t ||
      old.seed != seed ||
      old.resolve != resolve ||
      old.colors != colors;
}
