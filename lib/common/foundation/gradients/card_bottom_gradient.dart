import 'package:flutter/material.dart';

/// Bottom-up gradient overlay (transparent → opaque) — used over hero
/// images for bottom-content legibility.
class CardBottomGradient extends StatelessWidget {
  const CardBottomGradient({
    super.key,
    this.color = Colors.black,
    this.height,
    this.opacity = 0.45,
  });

  final Color color;
  final double? height;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
