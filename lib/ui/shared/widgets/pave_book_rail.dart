import 'package:flutter/material.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_book_card.dart';
import 'package:pave/ui/shared/widgets/pave_book_skeleton.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/ui/shared/widgets/pave_text.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Loading status for a horizontal book rail.
enum RailStatus { loading, loaded, empty, error }

/// A horizontal book rail with a section header and loading/empty/error states.
/// The list bleeds to the screen edge; the parent owns the gutter.
class PaveBookRail extends StatelessWidget {
  const PaveBookRail({
    super.key,
    required this.title,
    required this.status,
    required this.books,
    this.actionLabel,
    this.onAction,
    this.gutter = 16,
    this.cardWidth = 132,
    this.featuredFirst = false,
    this.onRetry,
    this.onTapBook,
    this.onToggleSave,
    this.isSaved,
  });

  final String title;
  final RailStatus status;
  final List<BookModel> books;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double gutter;
  final double cardWidth;
  final bool featuredFirst;
  final VoidCallback? onRetry;
  final void Function(BookModel book)? onTapBook;
  final void Function(BookModel book)? onToggleSave;
  final bool Function(BookModel book)? isSaved;

  // Cover (cardWidth / 0.66) + reserve for a 2-line title + author + gaps.
  double get _railHeight => cardWidth / 0.66 + 80;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: PaveSectionLabel(
            title,
            actionLabel: actionLabel,
            onAction: onAction,
          ),
        ),
        SizedBox(height: context.spacing.md),
        SizedBox(height: _railHeight, child: _body(context)),
      ],
    );
  }

  Widget _body(BuildContext context) {
    switch (status) {
      case RailStatus.loading:
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: gutter),
          itemCount: 4,
          separatorBuilder: (_, __) => SizedBox(width: context.spacing.md),
          itemBuilder: (_, __) => PaveBookSkeleton(width: cardWidth),
        );
      case RailStatus.error:
        return _MiniState(
          icon: PaveIconShape.retry,
          label: "Couldn't load this",
          actionLabel: onRetry != null ? 'Retry' : null,
          onAction: onRetry,
        );
      case RailStatus.empty:
        return const _MiniState(
          icon: PaveIconShape.aiMark,
          label: 'Nothing here yet',
        );
      case RailStatus.loaded:
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: gutter),
          itemCount: books.length,
          separatorBuilder: (_, __) => SizedBox(width: context.spacing.md),
          itemBuilder: (_, i) {
            final b = books[i];
            return PaveBookCard(
              title: b.title,
              author: b.authorLine,
              coverUrl: b.bestCover,
              width: cardWidth,
              featured: featuredFirst && i == 0,
              saved: isSaved?.call(b) ?? false,
              onTap: onTapBook == null ? null : () => onTapBook!(b),
              onToggleSave:
                  onToggleSave == null ? null : () => onToggleSave!(b),
            );
          },
        );
    }
  }
}

class _MiniState extends StatelessWidget {
  const _MiniState({
    required this.icon,
    required this.label,
    this.actionLabel,
    this.onAction,
  });

  final PaveIconShape icon;
  final String label;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.spacing.lg),
      child: Row(
        children: [
          PaveIcon(icon, size: 18, color: context.appColors.textMuted),
          SizedBox(width: context.spacing.sm),
          Text(
            label,
            style: context.textStyles.bodyMedium?.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(width: context.spacing.md),
            PavePressable(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: context.textStyles.labelLarge?.copyWith(
                  color: context.appColors.textPrimary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
