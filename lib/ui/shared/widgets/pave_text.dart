import 'package:flutter/material.dart';

import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Uppercase, wide-tracked section overline — ClickHouse's structural label
/// (letter-spacing ≈ 1.4). Optional trailing "see all" action in neon.
class PaveSectionLabel extends StatelessWidget {
  const PaveSectionLabel(
    this.text, {
    super.key,
    this.actionLabel,
    this.onAction,
  });

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text.toUpperCase(),
            style: context.textStyles.labelMedium?.copyWith(
              color: context.appColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontVariations: const [FontVariation('wght', 600)],
              letterSpacing: 1.4,
            ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel!.toUpperCase(),
                  style: context.textStyles.labelSmall?.copyWith(
                    color: ConstantColors.neonVolt,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(width: 2),
                const PaveIcon(
                  PaveIconShape.chevronRight,
                  size: 14,
                  color: ConstantColors.neonVolt,
                  style: PaveIconStyle.circuit,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Oversized display number — ClickHouse's "performance stat" treatment. The
/// number IS the argument: Inter Black at headline scale, neon-or-white.
class PaveStatNumber extends StatelessWidget {
  const PaveStatNumber({
    super.key,
    required this.value,
    required this.label,
    this.accent,
  });

  final String value;
  final String label;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: context.textStyles.displayLarge?.copyWith(
            color: accent ?? context.appColors.neutralWhite,
            fontWeight: FontWeight.w900,
            fontVariations: const [FontVariation('wght', 900)],
            height: 1.0,
          ),
        ),
        SizedBox(height: context.spacing.xs),
        Text(
          label.toUpperCase(),
          style: context.textStyles.labelSmall?.copyWith(
            color: context.appColors.textSecondary,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}
