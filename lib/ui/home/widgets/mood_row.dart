import 'package:flutter/material.dart';

import 'package:pave/data/models/preferences/mood.dart';
import 'package:pave/ui/shared/widgets/pave_chips.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Horizontal scrolling mood chips. Selecting one drives the avatar reaction
/// and a "Based on your mood" rail (handled by the controller).
class MoodRow extends StatelessWidget {
  const MoodRow({
    super.key,
    required this.moods,
    required this.selectedId,
    required this.onSelect,
    this.gutter = 16,
  });

  final List<MoodModel> moods;
  final String? selectedId;
  final void Function(MoodModel mood) onSelect;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: gutter),
        itemCount: moods.length,
        separatorBuilder: (_, __) => SizedBox(width: context.spacing.sm),
        itemBuilder: (_, i) {
          final m = moods[i];
          return PaveMoodChip(
            label: m.label,
            seed: m.seed,
            selected: m.id == selectedId,
            onTap: () => onSelect(m),
          );
        },
      ),
    );
  }
}
