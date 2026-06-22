import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// The Pave custom icon set — drawn entirely with [CustomPainter], no icon
/// package. Every glyph is defined ONCE as geometry (stroke paths + "energy
/// nodes") on a 24×24 grid, then rendered in one of three signature styles.
///
/// The signature motif is the **energy node**: a small glowing neon joint that
/// turns a plain line icon into something that reads as "alive / AI". Pick a
/// style at the Phase 0 checkpoint; the chosen one becomes the app default.
enum PaveIconShape {
  home,
  discover,
  search,
  profile,
  save,
  saved,
  send,
  aiMark,
  chat,
  chevronRight,
  close,
  retry,
}

/// The three visual directions on offer.
enum PaveIconStyle {
  /// Thin neon stroke, sharp joins, one filled neon node per glyph. Technical,
  /// purest ClickHouse.
  circuit,

  /// Neon stroke + soft neon glow halo + faint forest under-stroke. More alive.
  duotoneGlow,

  /// Glyph built from neon nodes joined by faint lines — node-graph / AI feel.
  constellation,
}

class PaveIcon extends StatelessWidget {
  const PaveIcon(
    this.shape, {
    super.key,
    this.size = 24,
    this.color,
    this.style = PaveIconStyle.circuit,
    this.glow = false,
    this.strokeWidth,
    this.active = false,
  });

  final PaveIconShape shape;
  final double size;

  /// Defaults to the theme's primary icon color (white in ClickHouse dark).
  final Color? color;
  final PaveIconStyle style;

  /// Force the glow halo on regardless of style (e.g. selected nav tab).
  final bool glow;
  final double? strokeWidth;

  /// Selected/active state — recolors to neon-volt.
  final bool active;

  @override
  Widget build(BuildContext context) {
    final base = active
        ? ConstantColors.neonVolt
        : (color ?? context.appColors.iconPrimary);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _PaveIconPainter(
          shape: shape,
          style: style,
          color: base,
          glow: glow || active,
          strokeWidth: strokeWidth ?? (size <= 20 ? 1.7 : 2.0),
        ),
      ),
    );
  }
}

/// Geometry for one glyph: stroke sub-paths + the energy-node positions.
class _Glyph {
  const _Glyph(this.strokes, this.nodes);
  final List<Path> strokes;
  final List<Offset> nodes;
}

class _PaveIconPainter extends CustomPainter {
  _PaveIconPainter({
    required this.shape,
    required this.style,
    required this.color,
    required this.glow,
    required this.strokeWidth,
  });

  final PaveIconShape shape;
  final PaveIconStyle style;
  final Color color;
  final bool glow;
  final double strokeWidth;

  static const double _grid = 24;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / _grid;
    canvas.save();
    canvas.scale(s, s);

    final glyph = _geometry(shape);
    const nodeColor = ConstantColors.neonVolt;

    switch (style) {
      case PaveIconStyle.circuit:
        _strokeAll(canvas, glyph.strokes, color, strokeWidth);
        _drawNodes(canvas, glyph.nodes, nodeColor, r: 1.4, glow: glow);
      case PaveIconStyle.duotoneGlow:
        // faint forest under-stroke, offset for depth
        _strokeAll(
          canvas,
          glyph.strokes,
          ConstantColors.forestGreen.withValues(alpha: 0.55),
          strokeWidth,
          translate: const Offset(0.6, 0.8),
        );
        if (glow) {
          _strokeAll(
            canvas,
            glyph.strokes,
            ConstantColors.neonVolt.withValues(alpha: 0.5),
            strokeWidth + 2.2,
            blur: 3.5,
          );
        }
        _strokeAll(canvas, glyph.strokes, color, strokeWidth);
        _drawNodes(canvas, glyph.nodes, nodeColor, r: 1.5, glow: true);
      case PaveIconStyle.constellation:
        _strokeAll(
          canvas,
          glyph.strokes,
          color.withValues(alpha: 0.35),
          strokeWidth * 0.8,
        );
        // emphasise the joints — the glyph reads as connected nodes
        final pts = <Offset>{...glyph.nodes, ..._pathEnds(glyph.strokes)};
        _drawNodes(canvas, pts.toList(), nodeColor, r: 1.7, glow: glow);
    }
    canvas.restore();
  }

  void _strokeAll(
    Canvas canvas,
    List<Path> strokes,
    Color c,
    double width, {
    Offset translate = Offset.zero,
    double? blur,
  }) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = c
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (blur != null) {
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    }
    for (final p in strokes) {
      canvas.drawPath(translate == Offset.zero ? p : p.shift(translate), paint);
    }
  }

  void _drawNodes(Canvas canvas, List<Offset> nodes, Color c,
      {double r = 1.5, bool glow = false}) {
    if (glow) {
      final halo = Paint()
        ..color = c.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      for (final n in nodes) {
        canvas.drawCircle(n, r + 1.6, halo);
      }
    }
    final dot = Paint()..color = c;
    for (final n in nodes) {
      canvas.drawCircle(n, r, dot);
    }
  }

  List<Offset> _pathEnds(List<Path> strokes) {
    // Endpoints of each sub-path's bounds corners give natural constellation
    // anchors without per-shape bookkeeping.
    final out = <Offset>[];
    for (final p in strokes) {
      final b = p.getBounds();
      out.add(b.topLeft);
      out.add(b.bottomRight);
    }
    return out;
  }

  // ── Glyph geometry on a 24×24 grid ───────────────────────────────────
  _Glyph _geometry(PaveIconShape shape) {
    switch (shape) {
      case PaveIconShape.home:
        final roof = Path()
          ..moveTo(3, 11)
          ..lineTo(12, 3.5)
          ..lineTo(21, 11);
        final body = Path()
          ..moveTo(5.5, 10)
          ..lineTo(5.5, 20.5)
          ..lineTo(18.5, 20.5)
          ..lineTo(18.5, 10);
        final door = Path()
          ..moveTo(10, 20.5)
          ..lineTo(10, 14.5)
          ..lineTo(14, 14.5)
          ..lineTo(14, 20.5);
        return _Glyph([roof, body, door], const [Offset(12, 3.5)]);
      case PaveIconShape.discover:
        final ring = Path()
          ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 9));
        final needle = Path()
          ..moveTo(8, 16)
          ..lineTo(13.5, 13.5)
          ..lineTo(16, 8)
          ..lineTo(10.5, 10.5)
          ..close();
        return _Glyph([ring, needle],
            const [Offset(16, 8), Offset(8, 16), Offset(12, 12)]);
      case PaveIconShape.search:
        final ring = Path()
          ..addOval(Rect.fromCircle(center: const Offset(10.5, 10.5), radius: 6.5));
        final handle = Path()
          ..moveTo(15.2, 15.2)
          ..lineTo(20.5, 20.5);
        return _Glyph([ring, handle], const [Offset(20.5, 20.5)]);
      case PaveIconShape.profile:
        final head = Path()
          ..addOval(Rect.fromCircle(center: const Offset(12, 8.5), radius: 4));
        final body = Path()
          ..moveTo(4.5, 20.5)
          ..cubicTo(5, 15.5, 9, 14, 12, 14)
          ..cubicTo(15, 14, 19, 15.5, 19.5, 20.5);
        return _Glyph([head, body], const [Offset(12, 8.5)]);
      case PaveIconShape.save:
        final mark = Path()
          ..moveTo(6.5, 4)
          ..lineTo(17.5, 4)
          ..lineTo(17.5, 20.5)
          ..lineTo(12, 16)
          ..lineTo(6.5, 20.5)
          ..close();
        return _Glyph([mark], const [Offset(12, 16)]);
      case PaveIconShape.saved:
        final mark = Path()
          ..moveTo(6.5, 4)
          ..lineTo(17.5, 4)
          ..lineTo(17.5, 20.5)
          ..lineTo(12, 16)
          ..lineTo(6.5, 20.5)
          ..close();
        return _Glyph([mark], const [Offset(12, 16), Offset(12, 9)]);
      case PaveIconShape.send:
        final plane = Path()
          ..moveTo(3.5, 12)
          ..lineTo(20.5, 4)
          ..lineTo(13, 20.5)
          ..lineTo(11, 13)
          ..close();
        return _Glyph([plane], const [Offset(20.5, 4)]);
      case PaveIconShape.aiMark:
        // Pave AI mark: a pointed 6-petal "neural bloom" knot with a glowing
        // energy-node core. Rosette-inspired (à la a knot mark) but sharp-
        // petaled to match our geometry, and tied to the energy-node motif.
        const c = Offset(12, 12);
        const petals = 6;
        const rIn = 2.7;
        const rOut = 9.3;
        const mid = (rIn + rOut) / 2;
        const halfW = 3.1;
        final strokes = List<Path>.generate(petals, (i) {
          final a = i * (2 * math.pi / petals) - math.pi / 2;
          final dir = Offset(math.cos(a), math.sin(a));
          final perp = Offset(-dir.dy, dir.dx);
          final base = c + dir * rIn;
          final tip = c + dir * rOut;
          final cp1 = c + dir * mid + perp * halfW;
          final cp2 = c + dir * mid - perp * halfW;
          return Path()
            ..moveTo(base.dx, base.dy)
            ..quadraticBezierTo(cp1.dx, cp1.dy, tip.dx, tip.dy)
            ..quadraticBezierTo(cp2.dx, cp2.dy, base.dx, base.dy)
            ..close();
        });
        return _Glyph(strokes, const [Offset(12, 12)]);
      case PaveIconShape.chat:
        final bubble = Path()
          ..addRRect(RRect.fromRectAndRadius(
            const Rect.fromLTWH(3.5, 4.5, 17, 12),
            const Radius.circular(3),
          ))
          ..moveTo(8, 16.5)
          ..lineTo(8, 20.5)
          ..lineTo(12.5, 16.5);
        return _Glyph(
          [bubble],
          const [Offset(8.5, 10.5), Offset(12, 10.5), Offset(15.5, 10.5)],
        );
      case PaveIconShape.chevronRight:
        final c = Path()
          ..moveTo(9, 5)
          ..lineTo(16, 12)
          ..lineTo(9, 19);
        return _Glyph([c], const [Offset(16, 12)]);
      case PaveIconShape.close:
        final a = Path()
          ..moveTo(6, 6)
          ..lineTo(18, 18);
        final b = Path()
          ..moveTo(18, 6)
          ..lineTo(6, 18);
        return _Glyph([a, b], const [Offset(12, 12)]);
      case PaveIconShape.retry:
        final arc = Path()
          ..addArc(
            Rect.fromCircle(center: const Offset(12, 12), radius: 7.5),
            -0.4,
            5.2,
          );
        final head = Path()
          ..moveTo(15.5, 4.5)
          ..lineTo(19, 6.5)
          ..lineTo(16.2, 9.5);
        return _Glyph([arc, head], const [Offset(19, 6.5)]);
    }
  }

  @override
  bool shouldRepaint(_PaveIconPainter old) =>
      old.shape != shape ||
      old.style != style ||
      old.color != color ||
      old.glow != glow ||
      old.strokeWidth != strokeWidth;
}
