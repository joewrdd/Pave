import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Token-driven shimmer placeholder shaped like a [PaveBookCard], for rail
/// loading states.
class PaveBookSkeleton extends StatelessWidget {
  const PaveBookSkeleton({super.key, this.width = 132});

  final double width;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.radii.card);
    Widget bar(double w, double h) => Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: ConstantColors.chNearBlack,
            borderRadius: BorderRadius.circular(context.radii.xs),
          ),
        );

    return Shimmer.fromColors(
      baseColor: ConstantColors.chNearBlack,
      highlightColor: ConstantColors.chHoverGray,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 0.66,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: ConstantColors.chNearBlack,
                  borderRadius: radius,
                ),
              ),
            ),
            SizedBox(height: context.spacing.sm),
            bar(width * 0.85, 12),
            SizedBox(height: context.spacing.xxs),
            bar(width * 0.55, 10),
          ],
        ),
      ),
    );
  }
}
