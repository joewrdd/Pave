import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// One search result row: cover + title/author/meta + save toggle.
class SearchResultTile extends StatelessWidget {
  const SearchResultTile({
    super.key,
    required this.book,
    required this.saved,
    required this.onTap,
    required this.onToggleSave,
  });

  final BookModel book;
  final bool saved;
  final VoidCallback onTap;
  final VoidCallback onToggleSave;

  @override
  Widget build(BuildContext context) {
    return PavePressable(
      onTap: onTap,
      scale: 0.99,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.spacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(context.radii.xs),
              child: SizedBox(
                width: 50,
                height: 74,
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.titleSmall?.copyWith(
                      color: context.appColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: context.spacing.xxs),
                  Text(
                    book.authorLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.bodySmall?.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                  if (book.averageRating != null ||
                      book.primaryCategory != null) ...[
                    SizedBox(height: context.spacing.xs),
                    Row(
                      children: [
                        if (book.averageRating != null) ...[
                          const PaveIcon(
                            PaveIconShape.aiMark,
                            size: 12,
                            active: true,
                          ),
                          SizedBox(width: context.spacing.xxs),
                          Text(
                            book.averageRating!.toStringAsFixed(1),
                            style: context.textStyles.labelSmall?.copyWith(
                              color: context.appColors.textSecondary,
                            ),
                          ),
                          SizedBox(width: context.spacing.sm),
                        ],
                        if (book.primaryCategory != null)
                          Flexible(
                            child: Text(
                              book.primaryCategory!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.labelSmall?.copyWith(
                                color: context.appColors.textMuted,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: context.spacing.sm),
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
                      size: 20,
                      active: saved,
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
        child: const PaveIcon(PaveIconShape.aiMark, size: 16, active: true),
      );
}
