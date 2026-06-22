import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/models/preferences/genre.dart';
import 'package:pave/data/models/preferences/mood.dart';
import 'package:pave/data/repositories/books/i_books_repository.dart';
import 'package:pave/data/repositories/saved_books/saved_books_repository.dart';
import 'package:pave/data/seed/seed_books.dart';
import 'package:pave/data/seed/seed_genres.dart';
import 'package:pave/data/seed/seed_moods.dart';
import 'package:pave/data/shared/controller/base_controller.dart';
import 'package:pave/routes/routes.dart';
import 'package:pave/ui/shared/widgets/pave_auth_prompt.dart';
import 'package:pave/ui/shared/widgets/pave_book_rail.dart' show RailStatus;

class DiscoverController extends BaseController {
  DiscoverController({
    required IBooksRepository books,
    required SavedBooksRepository saved,
  })  : _books = books,
        _saved = saved;

  final IBooksRepository _books;
  final SavedBooksRepository _saved;

  final Rxn<BookModel> hero = Rxn<BookModel>();
  final RxList<BookModel> trending = <BookModel>[].obs;
  final RxList<BookModel> fiction = <BookModel>[].obs;
  final RxList<BookModel> ideas = <BookModel>[].obs;

  final Rx<RailStatus> heroStatus = RailStatus.loading.obs;
  final Rx<RailStatus> trendingStatus = RailStatus.loading.obs;
  final Rx<RailStatus> fictionStatus = RailStatus.loading.obs;
  final Rx<RailStatus> ideasStatus = RailStatus.loading.obs;
  final RxInt savedVersion = 0.obs;

  final ScrollController scrollController = ScrollController();

  List<MoodModel> get moods => kSeedMoods;
  List<GenreModel> get genres => kSeedGenres;

  @override
  void onInit() {
    super.onInit();
    registerDisposer(scrollController.dispose);
    load();
  }

  Future<void> load() async {
    await Future.wait([_loadTrendingAndHero(), _loadFiction(), _loadIdeas()]);
  }

  Future<void> _loadTrendingAndHero() async {
    heroStatus.value = RailStatus.loading;
    trendingStatus.value = RailStatus.loading;
    try {
      final r = await _books.trending(limit: 20);
      if (r.isEmpty) {
        hero.value = kSeedTrending.first;
        trending.assignAll(kSeedTrending.skip(1).toList());
        heroStatus.value = RailStatus.loaded;
        trendingStatus.value = RailStatus.loaded;
        return;
      }
      hero.value = r.first;
      trending.assignAll(r.skip(1).toList());
      heroStatus.value = RailStatus.loaded;
      trendingStatus.value = RailStatus.loaded;
    } catch (_) {
      heroStatus.value = RailStatus.error;
      trendingStatus.value = RailStatus.error;
    }
  }

  Future<void> _loadFiction() async {
    fictionStatus.value = RailStatus.loading;
    try {
      final r = await _books.bySubject('fiction', limit: 18);
      fiction.assignAll(r);
      fictionStatus.value = r.isEmpty ? RailStatus.empty : RailStatus.loaded;
    } catch (_) {
      fictionStatus.value = RailStatus.error;
    }
  }

  Future<void> _loadIdeas() async {
    ideasStatus.value = RailStatus.loading;
    try {
      final r = await _books.bySubject('psychology', limit: 18);
      ideas.assignAll(r);
      ideasStatus.value = r.isEmpty ? RailStatus.empty : RailStatus.loaded;
    } catch (_) {
      ideasStatus.value = RailStatus.error;
    }
  }

  // Interactions
  bool isSaved(BookModel book) => isLoggedIn && _saved.isSaved(book.id);

  Future<void> toggleSave(BookModel book) async {
    if (!isLoggedIn) {
      await PaveAuthPrompt.show();
      return;
    }
    await _saved.toggle(book);
    savedVersion.value++;
  }

  void openBook(BookModel book) =>
      Get.toNamed<dynamic>(CustomRoutes.bookDetails, arguments: book);

  void exploreMood(MoodModel mood) => Get.toNamed<dynamic>(
        CustomRoutes.chat,
        arguments: {'prompt': 'I want a ${mood.label.toLowerCase()} book'},
      );

  void exploreGenre(GenreModel genre) => Get.toNamed<dynamic>(
        CustomRoutes.chat,
        arguments: {
          'prompt': 'Recommend a great ${genre.label.toLowerCase()} book',
        },
      );

  Future<void> retryTrending() => _loadTrendingAndHero();
  Future<void> retryFiction() => _loadFiction();
  Future<void> retryIdeas() => _loadIdeas();

  @override
  void onClose() {
    hero.close();
    trending.close();
    fiction.close();
    ideas.close();
    heroStatus.close();
    trendingStatus.close();
    fictionStatus.close();
    ideasStatus.close();
    savedVersion.close();
    super.onClose();
  }
}
