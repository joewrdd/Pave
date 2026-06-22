import 'package:flutter/material.dart';

import 'package:pave/ui/profile/logic/reader_progress.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/ui/shared/widgets/pave_text.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';
import 'package:pave/utils/theme/extensions/tokens/app_gradients.dart';

/// The reader's progression toward a fully-attuned profile — tier name, an
/// animated neon fill, the next nudge, and the step checklist (so some things
/// are clearly still to come).
class CompletionMeter extends StatelessWidget {
  const CompletionMeter({super.key, required this.progress});

  final ProfileProgress progress;

  @override
  Widget build(BuildContext context) {
    return PaveGlassCard(
      padding: EdgeInsets.all(context.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PaveSectionLabel('Reader level'),
          SizedBox(height: context.spacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  progress.tier,
                  style: context.textStyles.titleLarge?.copyWith(
                    color: context.appColors.neutralWhite,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${(progress.fraction * 100).round()}%',
                style: context.textStyles.titleMedium?.copyWith(
                  color: ConstantColors.neonVolt,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: context.spacing.md),
          _Bar(fraction: progress.fraction),
          if (progress.nextHint != null) ...[
            SizedBox(height: context.spacing.md),
            Row(
              children: [
                const PaveIcon(PaveIconShape.aiMark, size: 16, active: true),
                SizedBox(width: context.spacing.sm),
                Expanded(
                  child: Text(
                    progress.nextHint!,
                    style: context.textStyles.bodySmall?.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: context.spacing.md),
          for (final step in progress.steps) _StepRow(step: step),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.fraction});
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          height: 8,
          decoration: BoxDecoration(
            color: context.appColors.surfaceSubtle,
            borderRadius: BorderRadius.circular(context.radii.full),
          ),
          alignment: Alignment.centerLeft,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: fraction.clamp(0.0, 1.0)),
            duration: context.motion.slow,
            curve: Curves.easeOutCubic,
            builder: (_, value, __) => Container(
              width: constraints.maxWidth * value,
              height: 8,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [ConstantColors.neonVolt, AppGradients.bloomLime],
                ),
                borderRadius: BorderRadius.circular(context.radii.full),
                boxShadow: context.glows.neonSoft,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step});
  final ProfileStep step;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: context.spacing.sm),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: step.done
                  ? ConstantColors.neonVolt
                  : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: step.done
                    ? ConstantColors.neonVolt
                    : context.appColors.borderDefault,
                width: context.borders.thin,
              ),
            ),
            child: step.done
                ? const Icon(Icons.check, size: 12, color: ConstantColors.chBlack)
                : null,
          ),
          SizedBox(width: context.spacing.md),
          Expanded(
            child: Text(
              step.label,
              style: context.textStyles.bodyMedium?.copyWith(
                color: step.done
                    ? context.appColors.textSecondary
                    : context.appColors.neutralWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
