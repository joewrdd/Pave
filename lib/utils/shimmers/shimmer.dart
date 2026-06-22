import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/extensions/extensions.dart';

/// Skeleton shimmer block.
///
/// **§5 fix vs open_eats:** baseColor and highlightColor are now DISTINCT
/// (open_eats had both set to the same color, so no shimmer ever animated).
class CustomShimmerEffect extends StatelessWidget {
  const CustomShimmerEffect({
    super.key,
    required this.width,
    required this.height,
    this.radius = 15,
    this.color,
  });

  final double width;
  final double height;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final base = isDark
        ? context.appColors.slate800
        : context.appColors.slate200;
    final highlight = isDark
        ? context.appColors.slate700
        : context.appColors.slate100;

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color ?? base,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
