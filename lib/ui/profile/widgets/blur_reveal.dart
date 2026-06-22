import 'dart:ui';

import 'package:flutter/material.dart';

/// Wraps a personalization surface that "comes into focus" as Pave learns the
/// reader. While [locked], the child is blurred and an [overlay] hint floats on
/// top; once unlocked it renders sharp. [sigma] can scale with how far the
/// reader is from unlocking, so it literally sharpens with progress.
class BlurReveal extends StatelessWidget {
  const BlurReveal({
    super.key,
    required this.locked,
    required this.child,
    this.sigma = 9,
    this.overlay,
  });

  final bool locked;
  final Widget child;
  final double sigma;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    if (!locked) return child;
    return Stack(
      alignment: Alignment.center,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: child,
        ),
        if (overlay != null) overlay!,
      ],
    );
  }
}
