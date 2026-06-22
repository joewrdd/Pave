import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Press affordance shared by Pave's interactive surfaces: a quick scale-down
/// on tap with optional light haptic. Keeps the "alive" feel consistent and
/// token-driven (duration from `context.motion`).
class PavePressable extends StatefulWidget {
  const PavePressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
    this.haptic = true,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;
  final bool enabled;

  @override
  State<PavePressable> createState() => _PavePressableState();
}

class _PavePressableState extends State<PavePressable> {
  bool _down = false;

  bool get _active => widget.enabled && widget.onTap != null;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _active ? (_) => setState(() => _down = true) : null,
      onTapUp: _active ? (_) => setState(() => _down = false) : null,
      onTapCancel: _active ? () => setState(() => _down = false) : null,
      onTap: _active
          ? () {
              if (widget.haptic) HapticFeedback.lightImpact();
              widget.onTap!.call();
            }
          : null,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1.0,
        duration: context.motion.fast,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
