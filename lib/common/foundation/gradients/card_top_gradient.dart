import 'package:flutter/material.dart';

/// Top-down gradient overlay (transparent → opaque) — used over hero
/// images for top-bar legibility.
class CardTopGradient extends StatelessWidget {
  const CardTopGradient({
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
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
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
