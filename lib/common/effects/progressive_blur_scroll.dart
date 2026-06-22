import 'package:flutter/material.dart';
import 'package:progressive_blur/progressive_blur.dart';

/// iOS-style scroll-under-top-bar progressive blur.
///
/// Apply over a vertically scrolling child to fade content blur from
/// `0 → maxSigma` as the user scrolls past the top bar bottom.
class ProgressiveBlurScroll extends StatelessWidget {
  const ProgressiveBlurScroll({
    super.key,
    required this.scrollOffset,
    required this.topBarBottom,
    required this.child,
    this.blurStartOffset = 0.0,
    this.blurTransitionDistance = 72.0,
    this.maxSigma = 24.0,
    this.blurTextureDimensions = 256,
    this.fadeDistance = 72.0,
  });

  final double scrollOffset;
  final double topBarBottom;
  final Widget child;
  final double blurStartOffset;
  final double blurTransitionDistance;
  final double maxSigma;
  final int blurTextureDimensions;
  final double fadeDistance;

  double get blurProgress =>
      ((scrollOffset - blurStartOffset) / blurTransitionDistance)
          .clamp(0.0, 1.0);

  static double getTitleOpacity(double scrollOffset) {
    final progress = (scrollOffset / 50.0).clamp(0.0, 1.0);
    return 1.0 - progress;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final progress = blurProgress;

    final holdStop = (topBarBottom / screenHeight).clamp(0.05, 0.15);
    final fadeStart = ((topBarBottom + 20) / screenHeight).clamp(0.08, 0.18);
    final fadeMid =
        ((topBarBottom + fadeDistance * 0.6) / screenHeight).clamp(0.12, 0.25);
    final fadeEnd =
        ((topBarBottom + fadeDistance) / screenHeight).clamp(0.18, 0.35);

    return ProgressiveBlurWidget(
      sigma: maxSigma * progress,
      blurTextureDimensions: blurTextureDimensions,
      linearGradientBlur: LinearGradientBlur(
        values: const [1, 1, 0.7, 0.3, 0],
        stops: [0, holdStop, fadeStart, fadeMid, fadeEnd],
        start: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
      child: child,
    );
  }
}
