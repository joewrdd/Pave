import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/ui/home/bin/home_bindings.dart';
import 'package:pave/ui/home/controllers/home_controller.dart';
import 'package:pave/ui/home/widgets/ask_pave_bar.dart';
import 'package:pave/ui/home/widgets/home_header.dart';
import 'package:pave/ui/home/widgets/mood_row.dart';
import 'package:pave/ui/shared/widgets/pave_book_rail.dart';
import 'package:pave/ui/shared/widgets/pave_scroll_blur.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/routes/routes.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Home — the main Pave surface. Animated companion header, Ask-Pave entry,
/// mood chips, and live recommendation rails (local AI picks + Open Library).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<HomeController>()) {
      HomeBindings().dependencies();
    }
    final c = Get.find<HomeController>();
    final gutter = context.screenPadding;

    void openBook(BookModel b) =>
        Get.toNamed<dynamic>(CustomRoutes.bookDetails, arguments: b);
    void toggleSave(BookModel b) {
      HapticFeedback.lightImpact();
      c.toggleSave(b);
    }

    Widget rail({
      required String title,
      required Rx<RailStatus> status,
      required List<BookModel> Function() books,
      bool featuredFirst = false,
      VoidCallback? onRetry,
    }) {
      return Obx(() {
        c.savedVersion.value; // re-render save icons on toggle
        return PaveBookRail(
          title: title,
          status: status.value,
          books: books(),
          gutter: gutter,
          featuredFirst: featuredFirst,
          onRetry: onRetry,
          onTapBook: openBook,
          onToggleSave: toggleSave,
          isSaved: c.isSaved,
        );
      });
    }

    return PaveGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: RefreshIndicator(
          color: ConstantColors.neonVolt,
          backgroundColor: context.appColors.surfaceSubtle,
          onRefresh: c.loadFeed,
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
                child: Obx(
                  () => HomeHeader(
                    greeting: c.greeting,
                    avatarState: c.avatarState.value,
                    moodSeed: c.selectedMood?.seed,
                  ),
                ),
              ),
              SizedBox(height: context.spacing.lg),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: AskPaveBar(
                  onTap: () => Get.toNamed<dynamic>(CustomRoutes.chat),
                ),
              ),
              SizedBox(height: context.spacing.lg),
              Obx(
                () => MoodRow(
                  moods: c.moods,
                  selectedId: c.selectedMoodId.value,
                  onSelect: c.selectMood,
                  gutter: gutter,
                ),
              ),
              SizedBox(height: context.spacing.xl),

              // Based on your mood (only when a mood is picked)
              Obx(() {
                if (c.selectedMoodId.value == null) {
                  return const SizedBox.shrink();
                }
                c.savedVersion.value;
                return Padding(
                  padding: EdgeInsets.only(bottom: context.spacing.xl),
                  child: PaveBookRail(
                    title: 'Based on your ${c.selectedMood?.label.toLowerCase() ?? ''} mood',
                    status: c.moodStatus.value,
                    books: c.moodRail.toList(),
                    gutter: gutter,
                    onRetry: c.retryMood,
                    onTapBook: openBook,
                    onToggleSave: toggleSave,
                    isSaved: c.isSaved,
                  ),
                );
              }),

              rail(
                title: "Today's AI picks",
                status: c.picksStatus,
                books: () => c.dailyPicks.map((r) => r.book).toList(),
                featuredFirst: true,
                onRetry: c.retryPicks,
              ),
              SizedBox(height: context.spacing.xl),
              rail(
                title: 'Trending now',
                status: c.trendingStatus,
                books: () => c.trending.toList(),
                onRetry: c.retryTrending,
              ),
              SizedBox(height: context.spacing.xl),
              rail(
                title: 'Trending in fantasy',
                status: c.fantasyStatus,
                books: () => c.fantasy.toList(),
                onRetry: c.retryFantasy,
              ),
              SizedBox(height: context.spacing.xl),

              // Saved preview (only when there are saved books)
              Obx(() {
                if (!c.hasSaved) return const SizedBox.shrink();
                c.savedVersion.value;
                return PaveBookRail(
                  title: 'Saved for later',
                  status: RailStatus.loaded,
                  books: c.savedPreview.toList(),
                  gutter: gutter,
                  onTapBook: openBook,
                  onToggleSave: toggleSave,
                  isSaved: c.isSaved,
                );
              }),
            ],
            ),
          ),
        ),
      ),
    );
  }
}
