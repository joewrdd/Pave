import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/repositories/books/i_books_repository.dart';
import 'package:pave/data/repositories/saved_books/saved_books_repository.dart';
import 'package:pave/ui/books/controllers/book_details_controller.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_book_rail.dart';
import 'package:pave/ui/shared/widgets/pave_buttons.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/ui/shared/widgets/pave_scroll_blur.dart';
import 'package:pave/ui/shared/widgets/pave_text.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Book Details — a color-extracted hero: the cover's dominant hue fades into
/// the canvas, the cover glows in its own color and floats, with metadata,
/// description, and a "more like this" rail.
class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({super.key});

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  late final String _tag;
  late final BookDetailsController c;

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    final book =
        arg is BookModel ? arg : const BookModel(id: 'unknown', title: 'Book');
    _tag = 'book_${book.id}';
    if (!Get.isRegistered<BookDetailsController>(tag: _tag)) {
      Get.put<BookDetailsController>(
        BookDetailsController(
          books: Get.find<IBooksRepository>(),
          saved: Get.find<SavedBooksRepository>(),
          initial: book,
        ),
        tag: _tag,
      );
    }
    c = Get.find<BookDetailsController>(tag: _tag);
  }

  @override
  void dispose() {
    Get.delete<BookDetailsController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance
        .addPostFrameCallback((_) => FlutterNativeSplash.remove());
    final gutter = context.screenPadding;
    // The floating top bar sits above the scroll content; the content fills the
    // whole screen and scrolls UP behind it. That's the only layout where the
    // progressive blur (strongest at the very top) lands under the bar instead
    // of starting below it. Header height = safe-area + a 42px circle button
    // padded by spacing.sm top & bottom.
    final headerBottom = context.topSafeArea + 42 + context.spacing.sm * 2;
    return Scaffold(
      backgroundColor: ConstantColors.chBlack,
      body: Stack(
        children: [
          Positioned.fill(
            child: Obx(() => _AccentBackground(accent: c.accent.value)),
          ),
          Positioned.fill(child: _content(context, gutter, headerBottom)),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: _TopBar(controller: c, gutter: gutter),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, double gutter, double headerBottom) {
    return Obx(() {
      c.savedVersion.value;
      final book = c.book.value;
      final accent = c.accent.value ?? ConstantColors.neonVolt;
      return PaveScrollBlur(
        controller: c.scrollController,
        topBarBottom: headerBottom,
        child: ListView(
        controller: c.scrollController,
        padding: EdgeInsets.only(
          top: headerBottom + context.spacing.md,
          bottom: context.bottomSafeArea + context.spacing.xxl,
        ),
        children: [
          _Cover(book: book, accent: accent),
          SizedBox(height: context.spacing.xl),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Column(
              children: [
                Text(
                  book.title,
                  textAlign: TextAlign.center,
                  style: context.textStyles.headlineLarge?.copyWith(
                    color: context.appColors.neutralWhite,
                  ),
                ),
                SizedBox(height: context.spacing.xs),
                Text(
                  book.authorLine,
                  textAlign: TextAlign.center,
                  style: context.textStyles.titleMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: context.spacing.lg),
                _Meta(book: book),
                if (book.categories.isNotEmpty) ...[
                  SizedBox(height: context.spacing.lg),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: context.spacing.sm,
                    runSpacing: context.spacing.sm,
                    children: [
                      for (final cat in book.displayCategories.take(5))
                        _Tag(cat),
                    ],
                  ),
                ],
                SizedBox(height: context.spacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: Obx(
                        () => PaveButton.neon(
                          label: c.isSaved.value ? 'Saved' : 'Save book',
                          onTap: () {
                            HapticFeedback.lightImpact();
                            c.toggleSave();
                          },
                        ),
                      ),
                    ),
                    if (c.hasPreview) ...[
                      SizedBox(width: context.spacing.md),
                      Expanded(
                        child: PaveButton.ghost(
                          label: 'Preview',
                          onTap: c.openPreview,
                        ),
                      ),
                    ],
                  ],
                ),
                if (book.description != null) ...[
                  SizedBox(height: context.spacing.xl),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: PaveSectionLabel('About this book'),
                  ),
                  SizedBox(height: context.spacing.sm),
                  _Description(text: book.description!),
                ],
              ],
            ),
          ),
          SizedBox(height: context.spacing.xl),
          Obx(() {
            c.savedVersion.value;
            return PaveBookRail(
              title: 'More like this',
              status: c.similarStatus.value,
              books: c.similar.toList(),
              gutter: gutter,
              onRetry: c.retrySimilar,
              onTapBook: c.openBook,
              onToggleSave: c.toggleSaveBook,
              isSaved: c.isSavedBook,
            );
          }),
        ],
        ),
      );
    });
  }
}

class _AccentBackground extends StatelessWidget {
  const _AccentBackground({required this.accent});
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final a = accent ?? ConstantColors.neonVolt;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            a.withValues(alpha: 0.40),
            a.withValues(alpha: 0.12),
            ConstantColors.chBlack,
          ],
          stops: const [0.0, 0.30, 0.62],
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.book, required this.accent});
  final BookModel book;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.radii.card);
    final cover = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.5),
            blurRadius: 40,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: SizedBox(
          width: 172,
          height: 258,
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

    if (context.reduceMotion) return Center(child: cover);
    return Center(
      child: cover
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .moveY(
            begin: 0,
            end: -10,
            duration: 2600.ms,
            curve: Curves.easeInOut,
          ),
    );
  }

  Widget _plate(BuildContext context) => Container(
        alignment: Alignment.center,
        padding: EdgeInsets.all(context.spacing.md),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ConstantColors.chElevated, ConstantColors.chBlack],
          ),
        ),
        child: Text(
          book.title,
          textAlign: TextAlign.center,
          style: context.textStyles.titleLarge?.copyWith(
            color: ConstantColors.neonVolt.withValues(alpha: 0.85),
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}

class _Meta extends StatelessWidget {
  const _Meta({required this.book});
  final BookModel book;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      if (book.averageRating != null)
        _item(context, book.averageRating!.toStringAsFixed(1), 'Rating'),
      if (book.hasPrice)
        _item(context, '\$${book.price!.toStringAsFixed(2)}', 'Price'),
      if (book.pageCount != null) _item(context, '${book.pageCount}', 'Pages'),
      if (book.publishedDate != null)
        _item(context, book.publishedDate!, 'Year'),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: items);
  }

  Widget _item(BuildContext context, String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: context.textStyles.titleLarge?.copyWith(
            color: context.appColors.neutralWhite,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: context.spacing.xxs),
        Text(
          label.toUpperCase(),
          style: context.textStyles.labelSmall?.copyWith(
            color: context.appColors.textMuted,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.spacing.md,
        vertical: context.spacing.xs,
      ),
      decoration: BoxDecoration(
        color: ConstantColors.glassDark,
        borderRadius: BorderRadius.circular(context.radii.full),
        border: Border.all(
          color: context.appColors.borderDefault,
          width: context.borders.thin,
        ),
      ),
      child: Text(
        label,
        style: context.textStyles.labelMedium?.copyWith(
          color: context.appColors.textSecondary,
        ),
      ),
    );
  }
}

/// Collapsible description — small font, capped to 5 lines with show more/less,
/// so a long blurb doesn't dominate the screen.
class _Description extends StatefulWidget {
  const _Description({required this.text});
  final String text;

  @override
  State<_Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<_Description> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: context.motion.normal,
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          // Even smaller than bodySmall, white at low opacity — quiet supporting
          // copy that never competes with the title or the cover.
          child: Text(
            widget.text,
            maxLines: _expanded ? null : 5,
            overflow:
                _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            style: context.textStyles.labelSmall?.copyWith(
              color: context.appColors.neutralWhite
                  .withValues(alpha: context.opacity.muted),
              height: 1.6,
            ),
          ),
        ),
        SizedBox(height: context.spacing.smd),
        Align(
          alignment: Alignment.centerLeft,
          child: _ShowMorePill(
            expanded: _expanded,
            onTap: () => setState(() => _expanded = !_expanded),
          ),
        ),
      ],
    );
  }
}

/// The "Show more / Show less" control — a soft glass pill (white@20% fill,
/// full radius, faint drop-shadow) with tight 9px caption text, per the
/// supplied spec but drawn from our opacity / radius tokens.
class _ShowMorePill extends StatelessWidget {
  const _ShowMorePill({required this.expanded, required this.onTap});

  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PavePressable(
      onTap: onTap,
      scale: 0.92,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.spacing.sm, // 8
          vertical: context.spacing.xxs, // 2
        ),
        decoration: BoxDecoration(
          color: context.appColors.neutralWhite
              .withValues(alpha: context.opacity.soft), // white / 20%
          borderRadius: BorderRadius.circular(context.radii.full),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: context.opacity.hairline),
              blurRadius: 30,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          expanded ? 'Show less' : 'Show more',
          style: TextStyle(
            // Caption micro-type: 9/14, weight 590, tight tracking (spec).
            fontSize: 9,
            height: 14 / 9,
            fontWeight: FontWeight.w600,
            fontVariations: const [FontVariation('wght', 590)],
            letterSpacing: 9 * -0.02,
            color: context.appColors.neutralWhite,
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.controller, required this.gutter});
  final BookDetailsController controller;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: gutter,
        vertical: context.spacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _CircleIcon(
            shape: PaveIconShape.chevronRight,
            flip: true,
            onTap: () => Get.back<void>(),
          ),
          Obx(
            () => _CircleIcon(
              shape: controller.isSaved.value
                  ? PaveIconShape.saved
                  : PaveIconShape.save,
              active: controller.isSaved.value,
              onTap: () {
                HapticFeedback.lightImpact();
                controller.toggleSave();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({
    required this.shape,
    required this.onTap,
    this.active = false,
    this.flip = false,
  });

  final PaveIconShape shape;
  final VoidCallback onTap;
  final bool active;
  final bool flip;

  @override
  Widget build(BuildContext context) {
    final icon = PaveIcon(shape, size: 20, active: active);
    return PavePressable(
      onTap: onTap,
      scale: 0.85,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: ConstantColors.glassDark,
          shape: BoxShape.circle,
          border: Border.all(
            color: active
                ? ConstantColors.neonVolt
                : context.appColors.borderDefault,
            width: context.borders.thin,
          ),
        ),
        child: Center(
          child: flip ? Transform.rotate(angle: 3.14159, child: icon) : icon,
        ),
      ),
    );
  }
}
