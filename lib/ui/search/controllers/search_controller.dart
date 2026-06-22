import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/models/preferences/genre.dart';
import 'package:pave/data/models/preferences/mood.dart';
import 'package:pave/data/repositories/books/i_books_repository.dart';
import 'package:pave/data/repositories/preferences/recent_searches_repository.dart';
import 'package:pave/data/repositories/saved_books/saved_books_repository.dart';
import 'package:pave/data/seed/seed_genres.dart';
import 'package:pave/data/seed/seed_moods.dart';
import 'package:pave/data/shared/controller/base_controller.dart';
import 'package:pave/routes/routes.dart';
import 'package:pave/ui/shared/widgets/pave_auth_prompt.dart';

enum SearchStatus { idle, loading, results, noResults, error }

class BookSearchController extends BaseController with SearchableController {
  BookSearchController({
    required IBooksRepository books,
    required RecentSearchesRepository recent,
    required SavedBooksRepository saved,
  })  : _books = books,
        _recent = recent,
        _saved = saved;

  final IBooksRepository _books;
  final RecentSearchesRepository _recent;
  final SavedBooksRepository _saved;

  final TextEditingController inputController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final RxList<BookModel> results = <BookModel>[].obs;
  final Rx<SearchStatus> status = SearchStatus.idle.obs;
  final RxList<String> recentQueries = <String>[].obs;
  final RxInt savedVersion = 0.obs;

  Timer? _debounce;
  String _lastSubmitted = '';

  List<GenreModel> get genres => kSeedGenres;
  List<MoodModel> get moods => kSeedMoods;

  static const List<String> suggestedPrompts = [
    'Find me a dark fantasy book',
    'A short book about discipline',
    'Something like Atomic Habits',
    'I want a cozy fiction book',
    'A fast book about money',
  ];

  bool get hasQuery => searchQuery.value.trim().isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    initSearchable();
    recentQueries.assignAll(_recent.queries());
    inputController.addListener(() => onQueryChanged(inputController.text));
    registerDisposer(inputController.dispose);
    registerDisposer(scrollController.dispose);
    registerDisposer(() => _debounce?.cancel());
  }

  void onQueryChanged(String text) {
    updateSearchQuery(text);
    _debounce?.cancel();
    final q = text.trim();
    if (q.isEmpty) {
      status.value = SearchStatus.idle;
      results.clear();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 450), () => _search(q));
  }

  Future<void> _search(String query) async {
    _lastSubmitted = query;
    status.value = SearchStatus.loading;
    try {
      final r = await _books.search(query, limit: 24);
      results.assignAll(r);
      status.value = r.isEmpty ? SearchStatus.noResults : SearchStatus.results;
      if (r.isNotEmpty) _saveRecent(query);
    } catch (_) {
      status.value = SearchStatus.error;
    }
  }

  Future<void> searchSubject(String subject, String label) async {
    inputController.value = TextEditingValue(
      text: label,
      selection: TextSelection.collapsed(offset: label.length),
    );
    updateSearchQuery(label);
    _debounce?.cancel();
    status.value = SearchStatus.loading;
    try {
      final r = await _books.bySubject(subject, limit: 24);
      results.assignAll(r);
      status.value = r.isEmpty ? SearchStatus.noResults : SearchStatus.results;
      if (r.isNotEmpty) _saveRecent(label);
    } catch (_) {
      status.value = SearchStatus.error;
    }
  }

  void runRecent(String query) {
    inputController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    onQueryChanged(query);
  }

  void clearSearch() {
    _debounce?.cancel();
    inputController.clear();
    clearSearchQuery();
    results.clear();
    status.value = SearchStatus.idle;
  }

  Future<void> retry() => _search(_lastSubmitted);

  // AI intent search = hand off to chat seeded with the query.
  void askPave([String? query]) {
    final q = (query ?? searchQuery.value).trim();
    if (q.isEmpty) return;
    Get.toNamed<dynamic>(CustomRoutes.chat, arguments: {'prompt': q});
  }

  void _saveRecent(String query) {
    _recent.add(query);
    recentQueries.assignAll(_recent.queries());
  }

  Future<void> removeRecent(String query) async {
    await _recent.remove(query);
    recentQueries.assignAll(_recent.queries());
  }

  bool isSaved(BookModel b) => isLoggedIn && _saved.isSaved(b.id);

  Future<void> toggleSave(BookModel b) async {
    if (!isLoggedIn) {
      await PaveAuthPrompt.show();
      return;
    }
    await _saved.toggle(b);
    savedVersion.value++;
  }

  void openBook(BookModel b) =>
      Get.toNamed<dynamic>(CustomRoutes.bookDetails, arguments: b);

  @override
  void onClose() {
    _debounce?.cancel();
    results.close();
    status.close();
    recentQueries.close();
    savedVersion.close();
    super.onClose();
  }
}
