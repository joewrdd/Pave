import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:pave/data/models/recommendations/book_recommendation.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// A book recommendation inside an AI reply: cover + title/author + the local
/// AI's short reason + a save toggle. Tapping opens Book Details.
class ChatRecommendationCard extends StatelessWidget {
  const ChatRecommendationCard({
    super.key,
    required this.rec,
    required this.saved,
    required this.onTap,
    required this.onToggleSave,
  });

  final BookRecommendationModel rec;
  final bool saved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    final book = rec.book;
    return PavePressable(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        padding: EdgeInsets.all(context.spacing.sm),
        decoration: BoxDecoration(
          color: context.appColors.surfaceElevated,
          borderRadius: BorderRadius.circular(context.radii.card),
          border: Border.all(
            color: context.appColors.borderDefault,
            width: context.borders.thin,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(context.radii.xs),
              child: SizedBox(
                width: 46,
                height: 68,
                child: book.hasCover
                    ? CachedNetworkImage(
                        imageUrl: book.bestCover!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => _plate(context),
                        errorWidget: (_, __, ___) => _plate(context),
                      )
                    : _plate(context),
              ),
            ),
            SizedBox(width: context.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.titleSmall?.copyWith(
                      color: context.appColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    book.authorLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.bodySmall?.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: context.spacing.xs),
                  Text(
                    rec.reason,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.bodySmall?.copyWith(
                      color: ConstantColors.neonVolt.withValues(alpha: 0.85),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: context.spacing.xs),
            Semantics(
              button: true,
              label: saved ? 'Remove from saved' : 'Save book',
              child: PavePressable(
                onTap: onToggleSave,
                scale: 0.85,
                child: SizedBox.square(
                  dimension: 44,
                  child: Center(
                    child: PaveIcon(
                      saved ? PaveIconShape.saved : PaveIconShape.save,
                      size: 18,
                      active: saved,
                      style: PaveIconStyle.circuit,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _plate(BuildContext context) => Container(
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: ConstantColors.chElevated),
        child: const PaveIcon(
          PaveIconShape.aiMark,
          size: 18,
          active: true,
        ),
      );
}
