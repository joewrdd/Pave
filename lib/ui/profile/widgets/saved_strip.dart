import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/ui/shared/widgets/pave_buttons.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// The reader's shelf — a horizontal strip of saved covers, or a gentle invite
/// to start one.
class SavedStrip extends StatelessWidget {
  const SavedStrip({
    super.key,
    required this.books,
    required this.onTap,
    required this.onBrowse,
  });

  final List<BookModel> books;
  final ValueChanged<BookModel> onTap;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) {
      return PaveGlassCard(
        padding: EdgeInsets.all(context.spacing.lg),
        child: Column(
          children: [
            Text(
              'Your shelf is empty',
              style: context.textStyles.titleSmall?.copyWith(
                color: context.appColors.neutralWhite,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: context.spacing.xs),
            Text(
              'Save books you love and they will live here, on your device.',
              textAlign: TextAlign.center,
              style: context.textStyles.bodySmall?.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
            SizedBox(height: context.spacing.md),
            PaveButton.ghost(label: 'Find books to save', onTap: onBrowse),
          ],
        ),
      );
    }

    return SizedBox(
      height: 132,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: books.length,
        separatorBuilder: (_, __) => SizedBox(width: context.spacing.md),
        itemBuilder: (_, i) => _Cover(book: books[i], onTap: () => onTap(books[i])),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.book, required this.onTap});
  final BookModel book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.radii.card);
    return PavePressable(
      onTap: onTap,
      scale: 0.95,
      child: ClipRRect(
        borderRadius: radius,
        child: SizedBox(
          width: 88,
          height: 132,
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
    );
  }

  Widget _plate(BuildContext context) => Container(
        alignment: Alignment.center,
        padding: EdgeInsets.all(context.spacing.sm),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ConstantColors.chElevated, ConstantColors.chBlack],
          ),
        ),
        child: Text(
          book.title,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: context.textStyles.labelSmall?.copyWith(
            color: ConstantColors.neonVolt.withValues(alpha: 0.85),
          ),
        ),
      );
}
