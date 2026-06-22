import 'package:flutter/material.dart';

import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// A mood pill. Moods are the one place hue is encoded (per the "bloom"
/// decision): the seed color tints the dot and, when selected, a soft fill +
/// neon border + glow. Unselected stays strict charcoal-on-near-black.
class PaveMoodChip extends StatelessWidget {
  const PaveMoodChip({
    super.key,
    required this.label,
    required this.seed,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final Color seed;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PavePressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: context.motion.normal,
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(
          horizontal: context.spacing.md,
          vertical: context.spacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected
              ? seed.withValues(alpha: 0.18)
              : context.appColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(context.radii.full),
          border: Border.all(
            color: selected
                ? ConstantColors.neonVolt
                : context.appColors.borderDefault,
            width: selected ? context.borders.focus : context.borders.thin,
          ),
          boxShadow: selected ? context.glows.neonSoft : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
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
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
            SizedBox(width: context.spacing.sm),
            Text(
              label,
              style: context.textStyles.labelLarge?.copyWith(
                color: selected
                    ? context.appColors.neutralWhite
                    : context.appColors.textSecondary,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Suggested AI prompt chip — outlined pill with a neon spark, used in chat /
/// search / home to seed a conversation.
class PaveAiPromptChip extends StatelessWidget {
  const PaveAiPromptChip({
    super.key,
    required this.text,
    this.onTap,
  });

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PavePressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.spacing.md,
          vertical: context.spacing.smd,
        ),
        decoration: BoxDecoration(
          color: context.appColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(context.radii.full),
          border: Border.all(
            color: context.appColors.borderDefault,
            width: context.borders.thin,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PaveIcon(
              PaveIconShape.aiMark,
              size: 16,
              style: PaveIconStyle.duotoneGlow,
              glow: true,
            ),
            SizedBox(width: context.spacing.sm),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.bodySmall?.copyWith(
                  color: context.appColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
