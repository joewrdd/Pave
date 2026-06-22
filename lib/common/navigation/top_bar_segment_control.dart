import 'package:flutter/material.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Pill-shaped segment control for top-bar tabbed surfaces.
class TopBarSegmentControl extends StatelessWidget {
  const TopBarSegmentControl({
    super.key,
    required this.segments,
    required this.selectedIndex,
    required this.onSegmentTap,
  });

  final List<String> segments;
  final int selectedIndex;
  final ValueChanged<int> onSegmentTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.spacing.xxs),
      decoration: BoxDecoration(
        color: context.appColors.slate100,
        borderRadius: context.radii.fullBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(segments.length, (i) {
          final selected = i == selectedIndex;
          return GestureDetector(
            onTap: () => onSegmentTap(i),
            child: AnimatedContainer(
              duration: context.motion.fast,
              padding: EdgeInsets.symmetric(
                horizontal: context.spacing.md,
                vertical: context.spacing.sm,
              ),
              decoration: BoxDecoration(
                color: selected ? context.appColors.surfaceContainer : null,
                borderRadius: context.radii.fullBorder,
                boxShadow: selected ? context.shadows.sm : null,
              ),
              child: Text(
                segments[i],
                style: context.textStyles.labelMedium?.copyWith(
                  color: selected
                      ? context.appColors.textPrimary
                      : context.appColors.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
