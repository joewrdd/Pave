import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/ui/search/bin/search_bindings.dart';
import 'package:pave/ui/search/controllers/search_controller.dart';
import 'package:pave/ui/search/widgets/search_input_field.dart';
import 'package:pave/ui/search/widgets/search_result_tile.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/ui/shared/widgets/pave_chips.dart';
import 'package:pave/ui/shared/widgets/pave_feedback.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/ui/shared/widgets/pave_scroll_blur.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/ui/shared/widgets/pave_text.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Search — normal Open Library search + an AI intent handoff into chat.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  // The title + field stay pinned at the top; results scroll up and blur
  // beneath them. The header's height scales per responsive tier, so we measure
  // it (with a token estimate for the first frame) instead of hardcoding.
  final GlobalKey _headerKey = GlobalKey();
  double _headerHeight = 0;

  void _measureHeader() {
    final size = _headerKey.currentContext?.size;
    if (size == null) return;
    if ((size.height - _headerHeight).abs() > 0.5) {
      setState(() => _headerHeight = size.height);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<BookSearchController>()) {
      SearchBindings().dependencies();
    }
    final c = Get.find<BookSearchController>();
    final gutter = context.screenPadding;
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureHeader());

    final headerBottom = _headerHeight > 0
        ? _headerHeight
        : context.topSafeArea + context.spacing.md * 3 + 96;

    void toggleSave(BookModel b) {
      HapticFeedback.lightImpact();
      c.toggleSave(b);
    }

    return PaveGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Positioned.fill(
              child: PaveScrollBlur(
                controller: c.scrollController,
                topBarBottom: headerBottom,
                child: Obx(() {
                  c.savedVersion.value;
                  switch (c.status.value) {
                    case SearchStatus.idle:
                      return _Idle(
                        c: c,
                        gutter: gutter,
                        headerInset: headerBottom,
                      );
                    case SearchStatus.loading:
                      return _Loading(
                        gutter: gutter,
                        headerInset: headerBottom,
                      );
                    case SearchStatus.results:
                      return _Results(
                        c: c,
                        gutter: gutter,
                        headerInset: headerBottom,
                        onToggleSave: toggleSave,
                      );
                    case SearchStatus.noResults:
                      return Padding(
                        padding: EdgeInsets.only(top: headerBottom),
                        child: PaveEmptyState(
                          title: 'No matches found',
                          message:
                              'Nothing for “${c.searchQuery.value}”. Want Pave to take a swing at it?',
                          avatarState: PaveAvatarState.curious,
                          ctaLabel: 'Ask Pave instead',
                          onCta: () => c.askPave(),
                        ),
                      );
                    case SearchStatus.error:
                      return Padding(
                        padding: EdgeInsets.only(top: headerBottom),
                        child: PaveErrorState(onRetry: c.retry),
                      );
                  }
                }),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _Header(key: _headerKey, c: c, gutter: gutter),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pinned search header — the large "Search" title over the always-fixed input
/// field. Floats above the scrolling results so they blur beneath it.
class _Header extends StatelessWidget {
  const _Header({super.key, required this.c, required this.gutter});
  final BookSearchController c;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          gutter,
          context.spacing.md,
          gutter,
          context.spacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Search',
              style: context.textStyles.headlineLarge?.copyWith(
                color: context.appColors.neutralWhite,
              ),
            ),
            SizedBox(height: context.spacing.md),
            Obx(
              () => SearchInputField(
                controller: c.inputController,
                hasText: c.hasQuery,
                onClear: c.clearSearch,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AskPaveCard extends StatelessWidget {
  const _AskPaveCard({required this.query, required this.onTap});
  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PaveGlassCard(
      onTap: onTap,
      gradient: context.gradients.aiReply,
      child: Row(
        children: [
          const PaveIcon(PaveIconShape.aiMark, size: 22, active: true, glow: true),
          SizedBox(width: context.spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ask Pave about this',
                  style: context.textStyles.titleSmall?.copyWith(
                    color: context.appColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '“$query”',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const PaveIcon(
            PaveIconShape.chevronRight,
            size: 18,
            active: true,
            style: PaveIconStyle.circuit,
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.c,
    required this.gutter,
    required this.headerInset,
    required this.onToggleSave,
  });
  final BookSearchController c;
  final double gutter;
  final double headerInset;
  final void Function(BookModel) onToggleSave;

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: c.scrollController,
      padding: EdgeInsets.fromLTRB(
        gutter,
        headerInset + context.spacing.sm,
        gutter,
        context.bottomSafeArea + 104,
      ),
      children: [
        _AskPaveCard(query: c.searchQuery.value, onTap: () => c.askPave()),
        SizedBox(height: context.spacing.md),
        for (final b in c.results)
          SearchResultTile(
            book: b,
            saved: c.isSaved(b),
            onTap: () => c.openBook(b),
            onToggleSave: () => onToggleSave(b),
          ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.gutter, required this.headerInset});
  final double gutter;
  final double headerInset;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        gutter,
        headerInset + context.spacing.sm,
        gutter,
        context.spacing.sm,
      ),
      itemCount: 7,
      separatorBuilder: (_, __) => SizedBox(height: context.spacing.md),
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: ConstantColors.chNearBlack,
        highlightColor: ConstantColors.chHoverGray,
        child: Row(
          children: [
            Container(
              width: 50,
              height: 74,
              decoration: BoxDecoration(
                color: ConstantColors.chNearBlack,
                borderRadius: BorderRadius.circular(context.radii.xs),
              ),
            ),
            SizedBox(width: context.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bar(context, double.infinity, 13),
                  SizedBox(height: context.spacing.sm),
                  _bar(context, 120, 11),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bar(BuildContext context, double w, double h) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: ConstantColors.chNearBlack,
          borderRadius: BorderRadius.circular(context.radii.xs),
        ),
      );
}

class _Idle extends StatelessWidget {
  const _Idle({
    required this.c,
    required this.gutter,
    required this.headerInset,
  });
  final BookSearchController c;
  final double gutter;
  final double headerInset;

  @override
  Widget build(BuildContext context) {
    return ListView(
      controller: c.scrollController,
      padding: EdgeInsets.fromLTRB(
        gutter,
        headerInset + context.spacing.sm,
        gutter,
        context.bottomSafeArea + 104,
      ),
      children: [
        Obx(() {
          if (c.recentQueries.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PaveSectionLabel('Recent'),
              SizedBox(height: context.spacing.md),
              Wrap(
                spacing: context.spacing.sm,
                runSpacing: context.spacing.sm,
                children: [
                  for (final q in c.recentQueries)
                    _RecentChip(
                      label: q,
                      onTap: () => c.runRecent(q),
                      onRemove: () => c.removeRecent(q),
                    ),
                ],
              ),
              SizedBox(height: context.spacing.xl),
            ],
          );
        }),
        const PaveSectionLabel('Browse by genre'),
        SizedBox(height: context.spacing.md),
        Wrap(
          spacing: context.spacing.sm,
          runSpacing: context.spacing.sm,
          children: [
            for (final g in c.genres)
              _GenrePill(
                label: g.label,
                onTap: () => c.searchSubject(g.subject, g.label),
              ),
          ],
        ),
        SizedBox(height: context.spacing.xl),
        const PaveSectionLabel('By mood'),
        SizedBox(height: context.spacing.md),
        Wrap(
          spacing: context.spacing.sm,
          runSpacing: context.spacing.sm,
          children: [
            for (final m in c.moods)
              PaveMoodChip(
                label: m.label,
                seed: m.seed,
                onTap: () => c.searchSubject(
                  m.subjects.isNotEmpty ? m.subjects.first : 'fiction',
                  m.label,
                ),
              ),
          ],
        ),
        SizedBox(height: context.spacing.xl),
        const PaveSectionLabel('Try asking Pave'),
        SizedBox(height: context.spacing.md),
        Wrap(
          spacing: context.spacing.sm,
          runSpacing: context.spacing.sm,
          children: [
            for (final p in BookSearchController.suggestedPrompts)
              PaveAiPromptChip(text: p, onTap: () => c.askPave(p)),
          ],
        ),
      ],
    );
  }
}

class _RecentChip extends StatelessWidget {
  const _RecentChip({
    required this.label,
    required this.onTap,
    required this.onRemove,
  });
  final String label;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return PavePressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          context.spacing.md,
          context.spacing.sm,
          context.spacing.sm,
          context.spacing.sm,
        ),
        decoration: BoxDecoration(
          color: context.appColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(context.radii.full),
          border: Border.all(
            color: context.appColors.borderDefault,
            width: context.borders.thin,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: context.textStyles.labelLarge?.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
            SizedBox(width: context.spacing.xs),
            GestureDetector(
              onTap: onRemove,
              behavior: HitTestBehavior.opaque,
              child: PaveIcon(
                PaveIconShape.close,
                size: 14,
                color: context.appColors.iconMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenrePill extends StatelessWidget {
  const _GenrePill({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PavePressable(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.spacing.md,
          vertical: context.spacing.sm,
        ),
        decoration: BoxDecoration(
          color: context.appColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(context.radii.full),
          border: Border.all(
            color: context.appColors.borderDefault,
            width: context.borders.thin,
          ),
        ),
        child: Text(
          label,
          style: context.textStyles.labelLarge?.copyWith(
            color: context.appColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
