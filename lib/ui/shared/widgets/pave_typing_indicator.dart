import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Three neon dots that bob in sequence — the assistant "typing" state. Pair
/// with [PaveAssistantAvatar] in its thinking state.
class PaveTypingIndicator extends StatefulWidget {
  const PaveTypingIndicator({
    super.key,
    this.dotSize = 8,
    this.color,
  });

  final double dotSize;
  final Color? color;

  @override
  State<PaveTypingIndicator> createState() => _PaveTypingIndicatorState();
}

class _PaveTypingIndicatorState extends State<PaveTypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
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
    final color = widget.color ?? ConstantColors.neonVolt;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final v = (_c.value + i / 3) % 1.0;
          final lift = math.sin(v * 2 * math.pi).clamp(0.0, 1.0);
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: context.spacing.xxs),
            child: Transform.translate(
              offset: Offset(0, -lift * widget.dotSize * 0.6),
              child: Container(
                width: widget.dotSize,
                height: widget.dotSize,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.5 + 0.5 * lift),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.5 * lift),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
