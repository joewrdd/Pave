import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';
import 'package:pave/utils/theme/extensions/tokens/app_gradients.dart';

/// Visual/emotional states the Pave companion can express.
enum PaveAvatarState {
  idle,
  thinking,
  happy,
  curious,
  excited,
  recommending,
  error,
  loading,
}

/// The living Pave companion — a neon reading orb rendered entirely with
/// [CustomPainter]: breathing aura bloom, expressive eyes that change per
/// state, orbiting page glyphs, and drifting energy particles.
///
/// This is the FALLBACK implementation. When a `.riv` asset is supplied it can
/// drive a Rive state machine instead; the public API (state/size/mood/…) is
/// designed to map 1:1 onto Rive inputs so callers never change.
class PaveAssistantAvatar extends StatefulWidget {
  const PaveAssistantAvatar({
    super.key,
    this.state = PaveAvatarState.idle,
    this.size = 120,
    this.mood,
    this.showParticles = true,
    this.showGlow = true,
    this.semanticLabel,
  });

  final PaveAvatarState state;
  final double size;

  /// Optional mood seed color — tints the aura toward a mood without leaving
  /// the bloom palette. Null = signature neon aura.
  final Color? mood;
  final bool showParticles;
  final bool showGlow;
  final String? semanticLabel;

  @override
  State<PaveAssistantAvatar> createState() => _PaveAssistantAvatarState();
}

class _PaveAssistantAvatarState extends State<PaveAssistantAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Honor the OS "reduce motion" setting — hold a pleasant static frame
    // instead of looping. Re-evaluated whenever MediaQuery changes.
    if (context.reduceMotion) {
      _c.stop();
      _c.value = 0.25;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double get _speed => switch (widget.state) {
        PaveAvatarState.thinking || PaveAvatarState.loading => 1.6,
        PaveAvatarState.excited || PaveAvatarState.recommending => 2.2,
        PaveAvatarState.error => 0.6,
        _ => 1.0,
      };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel ?? 'Pave assistant, ${widget.state.name}',
      image: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimationView(
          listenable: _c,
          builder: (t) => CustomPaint(
            painter: _AvatarPainter(
              t: t * _speed,
              state: widget.state,
              mood: widget.mood,
              showParticles: widget.showParticles,
              showGlow: widget.showGlow,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tiny helper so we rebuild the painter on every tick with a `[0,1)` phase.
class AnimationView extends StatelessWidget {
  const AnimationView({super.key, required this.listenable, required this.builder});
  final Animation<double> listenable;
  final Widget Function(double t) builder;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: listenable,
        builder: (_, __) => builder(listenable.value),
      );
}

class _AvatarPainter extends CustomPainter {
  _AvatarPainter({
    required this.t,
    required this.state,
    required this.mood,
    required this.showParticles,
    required this.showGlow,
  });

  final double t; // animation phase (may exceed 1 due to speed; we wrap)
  final PaveAvatarState state;
  final Color? mood;
  final bool showParticles;
  final bool showGlow;

  static const _neon = ConstantColors.neonVolt;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width * 0.30; // orb radius
    final phase = t % 1.0;
    const tau = math.pi * 2;
    final breathe = 1 + 0.045 * math.sin(phase * tau);

    if (showGlow) _drawAura(canvas, c, size.width * 0.52 * breathe);
    if (showParticles) _drawParticles(canvas, c, size.width, phase);
    _drawOrbitPages(canvas, c, r * 2.05, phase);
    _drawOrb(canvas, c, r * breathe);
    _drawFace(canvas, c, r * breathe, phase);
  }

  void _drawAura(Canvas canvas, Offset c, double radius) {
    final seed = mood;
    final colors = seed != null
        ? [
            seed.withValues(alpha: 0.55),
            seed.withValues(alpha: 0.22),
            Colors.transparent,
          ]
        : [
            _neon.withValues(alpha: 0.50),
            AppGradients.bloomTeal.withValues(alpha: 0.26),
            AppGradients.bloomViolet.withValues(alpha: 0.16),
            Colors.transparent,
          ];
    final stops = seed != null
        ? const [0.0, 0.5, 1.0]
        : const [0.0, 0.45, 0.72, 1.0];
    final paint = Paint()
      ..shader = RadialGradient(colors: colors, stops: stops)
          .createShader(Rect.fromCircle(center: c, radius: radius));
    canvas.drawCircle(c, radius, paint);
  }

  void _drawParticles(Canvas canvas, Offset c, double w, double phase) {
    const tau = math.pi * 2;
    final p = Paint()..color = _neon;
    for (var i = 0; i < 7; i++) {
      final seedA = i * 1.7;
      final ang = seedA + phase * tau * (i.isEven ? 1 : -1) * 0.6;
      final dist = w * (0.30 + 0.16 * math.sin(phase * tau + i));
      final pos = c + Offset(math.cos(ang), math.sin(ang)) * dist;
      final tw = (0.4 + 0.6 * (0.5 + 0.5 * math.sin(phase * tau * 2 + i)));
      p.color = (i % 3 == 0 ? AppGradients.bloomTeal : _neon)
          .withValues(alpha: 0.7 * tw);
      canvas.drawCircle(pos, 1.1 + tw, p);
    }
  }

  void _drawOrbitPages(Canvas canvas, Offset c, double orbitR, double phase) {
    const tau = math.pi * 2;
    for (var i = 0; i < 3; i++) {
      final ang = phase * tau + i * (tau / 3);
      final pos = c + Offset(math.cos(ang), math.sin(ang) * 0.55) * orbitR;
      final scale = 0.8 + 0.2 * math.sin(ang); // depth cue
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.scale(scale);
      canvas.rotate(0.3 * math.sin(phase * tau + i));
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.round
        ..color = _neon.withValues(alpha: 0.5 + 0.4 * scale);
      final page = Path()
        ..moveTo(-4, -5)
        ..lineTo(2.5, -5)
        ..lineTo(4, -3.5)
        ..lineTo(4, 5)
        ..lineTo(-4, 5)
        ..close();
      canvas.drawPath(page, stroke);
      canvas.restore();
    }
  }

  void _drawOrb(Canvas canvas, Offset c, double r) {
    // Body: deep near-black core → neon rim glow.
    final body = Paint()
      ..shader = RadialGradient(
        colors: [
          ConstantColors.chElevated,
          ConstantColors.chBlack,
          _neon.withValues(alpha: 0.18),
        ],
        stops: const [0.0, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, body);

    // Neon rim
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = _neon.withValues(alpha: 0.9)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
    );

    // Top sheen
    final sheen = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(c + Offset(-r * 0.3, -r * 0.4), r * 0.35, sheen);

    // Bookmark antenna
    final ant = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..color = _neon;
    canvas.drawLine(c + Offset(0, -r), c + Offset(0, -r * 1.5), ant);
    canvas.drawCircle(c + Offset(0, -r * 1.5), 2.2, Paint()..color = _neon);
  }

  void _drawFace(Canvas canvas, Offset c, double r, double phase) {
    const tau = math.pi * 2;
    // Blink: brief triangular dip around phase 0.5.
    final blink = () {
      final d = (phase - 0.5).abs();
      return d < 0.04 ? (d / 0.04) : 1.0;
    }();
    final eyeColor = Paint()..color = _neon;
    final eyeDx = r * 0.42;
    final eyeY = c.dy - r * 0.05;
    final lookUp = state == PaveAvatarState.thinking ? -r * 0.18 : 0.0;

    void drawEye(double cx, {double scaleH = 1, double scaleW = 1}) {
      final h = r * 0.42 * scaleH * blink;
      final w = r * 0.26 * scaleW;
      final rect = Rect.fromCenter(
        center: Offset(cx, eyeY + lookUp),
        width: w * 2,
        height: h * 2,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(w)),
        eyeColor,
      );
    }

    void drawArcEye(double cx, {bool happy = true}) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = _neon;
      final rect = Rect.fromCenter(
        center: Offset(cx, eyeY + (happy ? r * 0.08 : -r * 0.02)),
        width: r * 0.5,
        height: r * 0.5,
      );
      // happy: upward smile-arc (∩ flipped → ⌣); error: downward
      canvas.drawArc(rect, happy ? math.pi : 0, math.pi, false, paint);
    }

    switch (state) {
      case PaveAvatarState.happy:
      case PaveAvatarState.recommending:
        drawArcEye(c.dx - eyeDx);
        drawArcEye(c.dx + eyeDx);
        _drawMouth(canvas, c, r, smile: 1);
      case PaveAvatarState.excited:
        drawEye(c.dx - eyeDx, scaleH: 1.25, scaleW: 1.15);
        drawEye(c.dx + eyeDx, scaleH: 1.25, scaleW: 1.15);
        _drawMouth(canvas, c, r, smile: 1.4);
      case PaveAvatarState.curious:
        drawEye(c.dx - eyeDx, scaleH: 0.9);
        drawEye(c.dx + eyeDx, scaleH: 1.3, scaleW: 1.2);
        _drawMouth(canvas, c, r, smile: 0.4);
      case PaveAvatarState.thinking:
        drawEye(c.dx - eyeDx, scaleH: 0.8, scaleW: 0.9);
        drawEye(c.dx + eyeDx, scaleH: 0.8, scaleW: 0.9);
        // thought dot
        final dotA = 0.5 + 0.5 * math.sin(phase * tau * 2);
        canvas.drawCircle(
          c + Offset(r * 0.7, -r * 0.7),
          2.0,
          Paint()..color = _neon.withValues(alpha: dotA),
        );
      case PaveAvatarState.loading:
        final o = 0.4 + 0.6 * (0.5 + 0.5 * math.sin(phase * tau * 2));
        eyeColor.color = _neon.withValues(alpha: o);
        drawEye(c.dx - eyeDx, scaleH: 0.5);
        drawEye(c.dx + eyeDx, scaleH: 0.5);
      case PaveAvatarState.error:
        drawArcEye(c.dx - eyeDx, happy: false);
        drawArcEye(c.dx + eyeDx, happy: false);
        _drawMouth(canvas, c, r, smile: -0.6);
      case PaveAvatarState.idle:
        drawEye(c.dx - eyeDx);
        drawEye(c.dx + eyeDx);
        _drawMouth(canvas, c, r, smile: 0.25);
    }
  }

  void _drawMouth(Canvas canvas, Offset c, double r, {required double smile}) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = _neon.withValues(alpha: 0.85);
    final y = c.dy + r * 0.42;
    final w = r * 0.4;
    final path = Path()
      ..moveTo(c.dx - w, y)
      ..quadraticBezierTo(c.dx, y + smile * r * 0.3, c.dx + w, y);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_AvatarPainter old) => true;
}
