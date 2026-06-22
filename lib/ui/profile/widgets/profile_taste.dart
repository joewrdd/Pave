import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:pave/data/models/preferences/genre.dart';
import 'package:pave/data/models/preferences/mood.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/ui/shared/widgets/pave_text.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// The "teach Pave your taste" surface — favorite genres, reading moods, and a
/// reading intention. Selections feed the Reader DNA and the completion meter.
class ProfileTasteSection extends StatelessWidget {
  const ProfileTasteSection({
    super.key,
    required this.genres,
    required this.selectedGenreIds,
    required this.onToggleGenre,
    required this.moods,
    required this.selectedMoodIds,
    required this.onToggleMood,
    required this.intentions,
    required this.selectedIntention,
    required this.onSelectIntention,
  });

  final List<GenreModel> genres;
  final Set<String> selectedGenreIds;
  final ValueChanged<String> onToggleGenre;

  final List<MoodModel> moods;
  final Set<String> selectedMoodIds;
  final ValueChanged<String> onToggleMood;

  final List<String> intentions;
  final String? selectedIntention;
  final ValueChanged<String> onSelectIntention;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PaveSectionLabel('Favorite genres'),
        SizedBox(height: context.spacing.md),
        _wrap([
          for (final g in genres)
            _TasteChip(
              label: g.label,
              selected: selectedGenreIds.contains(g.id),
              onTap: () => onToggleGenre(g.id),
            ),
        ], context),
        SizedBox(height: context.spacing.xl),
        const PaveSectionLabel('Reading moods'),
        SizedBox(height: context.spacing.md),
        _wrap([
          for (final m in moods)
            _TasteChip(
              label: m.label,
              selected: selectedMoodIds.contains(m.id),
              seed: m.seed,
              onTap: () => onToggleMood(m.id),
            ),
        ], context),
        SizedBox(height: context.spacing.xl),
        const PaveSectionLabel('Reading intention'),
        SizedBox(height: context.spacing.md),
        _wrap([
          for (final i in intentions)
            _TasteChip(
              label: i,
              selected: selectedIntention == i,
              onTap: () => onSelectIntention(i),
            ),
        ], context),
      ],
    );
  }

  Widget _wrap(List<Widget> children, BuildContext context) => Wrap(
        spacing: context.spacing.sm,
        runSpacing: context.spacing.sm,
        children: children,
      );
}

class _TasteChip extends StatelessWidget {
  const _TasteChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.seed,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? seed;

  @override
  Widget build(BuildContext context) {
    final accent = seed ?? ConstantColors.neonVolt;
    return PavePressable(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: context.motion.fast,
        padding: EdgeInsets.symmetric(
          horizontal: context.spacing.md,
          vertical: context.spacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.14)
              : context.appColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(context.radii.full),
          border: Border.all(
            color: selected ? accent : context.appColors.borderDefault,
            width: context.borders.thin,
          ),
          boxShadow: selected
              ? [BoxShadow(color: accent.withValues(alpha: 0.25), blurRadius: 14)]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (seed != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              ),
              SizedBox(width: context.spacing.sm),
            ],
            Text(
              label,
              style: context.textStyles.labelLarge?.copyWith(
                color: selected
                    ? context.appColors.neutralWhite
                    : context.appColors.textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
