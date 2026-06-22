import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Our own hand-drawn Apple mark — a clean apple silhouette (two-lobe body with
/// a top dimple, a bite on the right, and a leaf). Monochrome so it can wear our
/// palette instead of the official black.
class AppleMark extends StatelessWidget {
  const AppleMark({super.key, this.size = 22, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _AppleMarkPainter(color));
}

class _AppleMarkPainter extends CustomPainter {
  _AppleMarkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;

    // Two overlapping lobes → an apple body with the signature top dimple.
    final left = Path()
      ..addOval(Rect.fromCircle(
          center: Offset(w * 0.40, h * 0.60), radius: w * 0.265));
    final right = Path()
      ..addOval(Rect.fromCircle(
          center: Offset(w * 0.60, h * 0.60), radius: w * 0.265));
    var body = Path.combine(PathOperation.union, left, right);

    // Gently flatten the very top center so the dimple reads cleanly.
    final topTrim = Path()
      ..addRect(Rect.fromLTWH(w * 0.30, h * 0.20, w * 0.40, h * 0.12));
    body = Path.combine(PathOperation.difference, body, topTrim);

    // The bite.
    final bite = Path()
      ..addOval(Rect.fromCircle(
          center: Offset(w * 0.92, h * 0.56), radius: w * 0.17));
    body = Path.combine(PathOperation.difference, body, bite);

    canvas.drawPath(body, paint);

    // Leaf on the top dimple.
    final leaf = Path();
    final base = Offset(w * 0.54, h * 0.30);
    final tip = Offset(w * 0.66, h * 0.14);
    leaf
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(w * 0.72, h * 0.26, tip.dx, tip.dy)
      ..quadraticBezierTo(w * 0.50, h * 0.20, base.dx, base.dy)
      ..close();
    canvas.drawPath(leaf, paint);
  }

  @override
  bool shouldRepaint(_AppleMarkPainter old) => old.color != color;
}

/// Our own hand-drawn Google "G" — the open ring with the inward bar, in a
/// single colour (our palette) rather than the four-colour original.
class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key, this.size = 22, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _GoogleMarkPainter(color));
}

class _GoogleMarkPainter extends CustomPainter {
  _GoogleMarkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.40;
    final stroke = size.shortestSide * 0.20;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt
      ..isAntiAlias = true;

    // Ring with an opening on the right (gap centred on 3 o'clock).
    const gap = 0.62; // radians of opening, centred at angle 0
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      gap / 2,
      2 * math.pi - gap,
      false,
      paint,
    );

    // The inward horizontal bar at mid-height, from the opening toward centre.
    final barPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final barLeft = c.dx + r * 0.02;
    final barRight = c.dx + r + stroke / 2;
    final barRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(barLeft, c.dy - stroke / 2, barRight, c.dy + stroke / 2),
      Radius.circular(stroke * 0.15),
    );
    canvas.drawRRect(barRect, barPaint);
  }

  @override
  bool shouldRepaint(_GoogleMarkPainter old) => old.color != color;
}
