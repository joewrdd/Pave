import 'package:flutter/material.dart';

import 'package:pave/ui/profile/logic/reader_dna.dart';
import 'package:pave/ui/profile/painters/reader_dna_painter.dart';
import 'package:pave/ui/profile/widgets/blur_reveal.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/ui/shared/widgets/pave_text.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// The collectible "reader pass" — the generative Reader DNA signature, the
/// assigned archetype, and the facet strands that compose it. Stays blurred and
/// "coming into focus" until the reader has saved enough for Pave to resolve it.
class ReaderDnaCard extends StatefulWidget {
  const ReaderDnaCard({
    super.key,
    required this.dna,
    required this.resolve,
    required this.locked,
    required this.savesRemaining,
    required this.savedCount,
    required this.revealThreshold,
  });

  final ReaderDna dna;
  final double resolve;
  final bool locked;
  final int savesRemaining;
  final int savedCount;
  final int revealThreshold;

  @override
  State<ReaderDnaCard> createState() => _ReaderDnaCardState();
}

class _ReaderDnaCardState extends State<ReaderDnaCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _c.stop();
      _c.value = 0;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dna = widget.dna;
    final accent = dna.accent;

    return PaveGlassCard(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          accent.withValues(alpha: 0.14),
          ConstantColors.chBlack.withValues(alpha: 0.0),
        ],
      ),
      padding: EdgeInsets.all(context.spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: PaveSectionLabel('Reader DNA')),
              Text(
                dna.signature,
                style: context.textStyles.labelSmall?.copyWith(
                  color: accent.withValues(alpha: 0.9),
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: context.spacing.md),
          BlurReveal(
            locked: widget.locked,
            overlay: _lockOverlay(context),
            child: Column(
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (_, __) => CustomPaint(
                      painter: ReaderDnaPainter(
                        seed: dna.seed,
                        colors: dna.palette,
                        resolve: widget.resolve,
                        t: _c.value,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: context.spacing.sm),
                Text(
                  dna.archetype.name,
                  textAlign: TextAlign.center,
                  style: context.textStyles.headlineSmall?.copyWith(
                    color: context.appColors.neutralWhite,
                  ),
                ),
                SizedBox(height: context.spacing.xs),
                Text(
                  dna.archetype.tagline,
                  textAlign: TextAlign.center,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: context.appColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                if (dna.facets.isNotEmpty) ...[
                  SizedBox(height: context.spacing.md),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: context.spacing.md,
                    runSpacing: context.spacing.xs,
                    children: [
                      for (final f in dna.facets.take(3)) _FacetDot(facet: f),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _lockOverlay(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.spacing.md,
        vertical: context.spacing.sm,
      ),
      decoration: BoxDecoration(
        color: ConstantColors.chBlack.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(context.radii.full),
        border: Border.all(
          color: context.appColors.borderDefault,
          width: context.borders.thin,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PaveIcon(PaveIconShape.aiMark, size: 16, active: true),
          SizedBox(width: context.spacing.sm),
          Flexible(
            child: Text(
              widget.savedCount == 0
                  ? 'Save books to reveal your Reader DNA'
                  : 'Save ${widget.savesRemaining} more to reveal your Reader DNA',
              style: context.textStyles.labelMedium?.copyWith(
                color: context.appColors.neutralWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FacetDot extends StatelessWidget {
  const _FacetDot({required this.facet});
  final ReaderFacet facet;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: facet.color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: facet.color.withValues(alpha: 0.6),
                blurRadius: 8,
              ),
            ],
          ),
        ),
        SizedBox(width: context.spacing.xs),
        Text(
          facet.label,
          style: context.textStyles.labelMedium?.copyWith(
            color: context.appColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
