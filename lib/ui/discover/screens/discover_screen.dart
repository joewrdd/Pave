import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/ui/discover/bin/discover_bindings.dart';
import 'package:pave/ui/discover/controllers/discover_controller.dart';
import 'package:pave/ui/discover/widgets/discover_hero.dart';
import 'package:pave/ui/discover/widgets/explore_tile.dart';
import 'package:pave/ui/shared/widgets/pave_book_rail.dart';
import 'package:pave/ui/shared/widgets/pave_scroll_blur.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/ui/shared/widgets/pave_text.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/tokens/app_gradients.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Discover — an AI-native book magazine: editorial hero, explore-by-mood/genre
/// bloom tiles, and Open Library rails.
class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  static const _genreHues = [
    Color(0xFFFFB347), // amber
    AppGradients.bloomViolet,
    AppGradients.bloomLime,
    AppGradients.bloomTeal,
    AppGradients.bloomCyan,
    AppGradients.bloomMagenta,
    Color(0xFF8AB0FF),
    Color(0xFFFAFF69),
    Color(0xFFFF8A6B),
    Color(0xFF6BE3A0),
  ];

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<DiscoverController>()) {
      DiscoverBindings().dependencies();
    }
    final c = Get.find<DiscoverController>();
    final gutter = context.screenPadding;

    void toggleSave(BookModel b) {
      HapticFeedback.lightImpact();
      c.toggleSave(b);
    }

    Widget rail({
      required String title,
      required Rx<RailStatus> status,
      required List<BookModel> Function() books,
      VoidCallback? onRetry,
    }) =>
        Obx(() {
          c.savedVersion.value;
          return PaveBookRail(
            title: title,
            status: status.value,
            books: books(),
            gutter: gutter,
            onRetry: onRetry,
            onTapBook: c.openBook,
            onToggleSave: toggleSave,
            isSaved: c.isSaved,
          );
        });

    return PaveGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: RefreshIndicator(
          color: ConstantColors.neonVolt,
          backgroundColor: context.appColors.surfaceSubtle,
          onRefresh: c.load,
          child: PaveScrollBlur(
            controller: c.scrollController,
            topBarBottom: context.topSafeArea + context.spacing.lg,
            child: ListView(
              controller: c.scrollController,
              padding: EdgeInsets.only(
                top: context.topSafeArea + context.spacing.md,
                bottom: context.bottomSafeArea + 104,
              ),
              children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Discover',
                      style: context.textStyles.displayLarge?.copyWith(
                        color: context.appColors.neutralWhite,
                      ),
                    ),
                    SizedBox(height: context.spacing.xxs),
                    Text(
                      'An AI book magazine for trends, moods, and ideas.',
                      style: context.textStyles.bodyLarge?.copyWith(
                        color: context.appColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: context.spacing.lg),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: Obx(
                  () => DiscoverHero(
                    book: c.hero.value,
                    loading: c.heroStatus.value == RailStatus.loading,
                    onTap: () {
                      final h = c.hero.value;
                      if (h != null) c.openBook(h);
                    },
                  ),
                ),
              ),
              SizedBox(height: context.spacing.xl),

              _ExploreSection(
                title: 'Explore by mood',
                gutter: gutter,
                tiles: [
                  for (final m in c.moods)
                    ExploreTile(
                      label: m.label,
                      seed: m.seed,
                      onTap: () => c.exploreMood(m),
                    ),
                ],
              ),
              SizedBox(height: context.spacing.xl),

              rail(
                title: 'Trending now',
                status: c.trendingStatus,
                books: () => c.trending.toList(),
                onRetry: c.retryTrending,
              ),
              SizedBox(height: context.spacing.xl),

              _ExploreSection(
                title: 'Explore by genre',
                gutter: gutter,
                tiles: [
                  for (var i = 0; i < c.genres.length; i++)
                    ExploreTile(
                      label: c.genres[i].label,
                      seed: _genreHues[i % _genreHues.length],
                      onTap: () => c.exploreGenre(c.genres[i]),
                    ),
                ],
              ),
              SizedBox(height: context.spacing.xl),

              rail(
                title: 'Fresh in fiction',
                status: c.fictionStatus,
                books: () => c.fiction.toList(),
                onRetry: c.retryFiction,
              ),
              SizedBox(height: context.spacing.xl),
              rail(
                title: 'Big ideas',
                status: c.ideasStatus,
                books: () => c.ideas.toList(),
                onRetry: c.retryIdeas,
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExploreSection extends StatelessWidget {
  const _ExploreSection({
    required this.title,
    required this.tiles,
    required this.gutter,
  });

  final String title;
  final List<Widget> tiles;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: PaveSectionLabel(title),
        ),
        SizedBox(height: context.spacing.md),
        SizedBox(
          height: 76,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: gutter),
            itemCount: tiles.length,
            separatorBuilder: (_, __) => SizedBox(width: context.spacing.md),
            itemBuilder: (_, i) => tiles[i],
          ),
        ),
      ],
    );
  }
}
