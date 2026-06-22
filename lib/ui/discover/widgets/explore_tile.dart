import 'package:flutter/material.dart';

import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// A colorful "explore by mood/genre" tile — the one place the bloom palette
/// gets to bloom. Tapping deep-links into a seeded chat.
class ExploreTile extends StatelessWidget {
  const ExploreTile({
    super.key,
    required this.label,
    required this.seed,
    required this.onTap,
    this.width = 132,
    this.height = 76,
  });

  final String label;
  final Color seed;
  final VoidCallback onTap;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return PavePressable(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.radii.card),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              seed.withValues(alpha: 0.28),
              ConstantColors.chBlack,
            ],
          ),
          border: Border.all(
            color: seed.withValues(alpha: 0.5),
            width: context.borders.thin,
          ),
        ),
        child: Stack(
          children: [
            // corner bloom
            Positioned(
              top: -12,
              right: -12,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      seed.withValues(alpha: 0.55),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(context.spacing.md),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: seed,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: seed.withValues(alpha: 0.6),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    label,
                    style: context.textStyles.titleSmall?.copyWith(
                      color: context.appColors.neutralWhite,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
