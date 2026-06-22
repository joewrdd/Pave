import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/models/preferences/mood.dart';
import 'package:pave/data/models/recommendations/book_recommendation.dart';
import 'package:pave/data/repositories/books/i_books_repository.dart';
import 'package:pave/data/repositories/recommendations/recommendations_repository.dart';
import 'package:pave/data/repositories/saved_books/saved_books_repository.dart';
import 'package:pave/data/seed/seed_moods.dart';
import 'package:pave/data/shared/controller/base_controller.dart';
import 'package:pave/data/shared/session/user_session_manager.dart';
import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/ui/shared/widgets/pave_auth_prompt.dart';
import 'package:pave/ui/shared/widgets/pave_book_rail.dart' show RailStatus;

class HomeController extends BaseController {
  HomeController({
    required RecommendationsRepository recommender,
    required IBooksRepository books,
    required SavedBooksRepository saved,
    required UserSessionManager session,
  })  : _recommender = recommender,
        _books = books,
        _saved = saved,
        _session = session;

  final RecommendationsRepository _recommender;
  final IBooksRepository _books;
  final SavedBooksRepository _saved;
  final UserSessionManager _session;

  // Feed data
  final RxList<BookRecommendationModel> dailyPicks = <BookRecommendationModel>[].obs;
  final RxList<BookModel> trending = <BookModel>[].obs;
  final RxList<BookModel> fantasy = <BookModel>[].obs;
  final RxList<BookModel> moodRail = <BookModel>[].obs;
  final RxList<BookModel> savedPreview = <BookModel>[].obs;

  // Rail statuses
  final Rx<RailStatus> picksStatus = RailStatus.loading.obs;
  final Rx<RailStatus> trendingStatus = RailStatus.loading.obs;
  final Rx<RailStatus> fantasyStatus = RailStatus.loading.obs;
  final Rx<RailStatus> moodStatus = RailStatus.empty.obs;

  // Mood selection + reactive avatar
  final RxnString selectedMoodId = RxnString();
  final Rx<PaveAvatarState> avatarState = PaveAvatarState.happy.obs;

  /// Bumps when saved state changes so every rail re-renders its save icons.
  final RxInt savedVersion = 0.obs;

  bool isSaved(BookModel b) => isLoggedIn && _saved.isSaved(b.id);

  Future<void> toggleSave(BookModel b) async {
    if (!isLoggedIn) {
      await PaveAuthPrompt.show();
      return;
    }
    await _saved.toggle(b);
    _refreshSaved();
    savedVersion.value++;
  }

  final ScrollController scrollController = ScrollController();

  List<MoodModel> get moods => kSeedMoods;

  String get greeting {
    final h = DateTime.now().hour;
    final part = h < 12
        ? 'Good morning'
        : (h < 18 ? 'Good afternoon' : 'Good evening');
    final name = _session.isLoggedIn ? _session.userDisplayName : null;
    return name != null && name != 'Guest' ? '$part, $name' : part;
  }

  bool get hasSaved => savedPreview.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    registerDisposer(scrollController.dispose);
    loadFeed();
  }

  Future<void> loadFeed() async {
    _refreshSaved();
    await Future.wait([_loadPicks(), _loadTrending(), _loadFantasy()]);
  }

  void _refreshSaved() => savedPreview
      .assignAll(isLoggedIn ? _saved.savedBooks().take(12) : const <BookModel>[]);

  Future<void> _loadPicks() async {
    picksStatus.value = RailStatus.loading;
    try {
      final r = await _recommender.dailyPicks(max: 8);
      dailyPicks.assignAll(r);
      picksStatus.value = r.isEmpty ? RailStatus.empty : RailStatus.loaded;
    } catch (_) {
      picksStatus.value = RailStatus.error;
    }
  }

  Future<void> _loadTrending() async {
    trendingStatus.value = RailStatus.loading;
    try {
      final r = await _books.trending(limit: 16);
      trending.assignAll(r);
      trendingStatus.value = r.isEmpty ? RailStatus.empty : RailStatus.loaded;
    } catch (_) {
      trendingStatus.value = RailStatus.error;
    }
  }

  Future<void> _loadFantasy() async {
    fantasyStatus.value = RailStatus.loading;
    try {
      final r = await _books.bySubject('fantasy', limit: 16);
      fantasy.assignAll(r);
      fantasyStatus.value = r.isEmpty ? RailStatus.empty : RailStatus.loaded;
    } catch (_) {
      fantasyStatus.value = RailStatus.error;
    }
  }

  Future<void> selectMood(MoodModel mood) async {
    if (selectedMoodId.value == mood.id) {
      // toggle off
      selectedMoodId.value = null;
      moodRail.clear();
      moodStatus.value = RailStatus.empty;
      avatarState.value = PaveAvatarState.happy;
      return;
    }
    selectedMoodId.value = mood.id;
    await _loadMoodRail(mood.id);
  }

  Future<void> _loadMoodRail(String moodId) async {
    avatarState.value = PaveAvatarState.curious;
    moodStatus.value = RailStatus.loading;
    try {
      final r = await _recommender.forMood(moodId, max: 14);
      moodRail.assignAll(r);
      moodStatus.value = r.isEmpty ? RailStatus.empty : RailStatus.loaded;
      avatarState.value =
          r.isEmpty ? PaveAvatarState.curious : PaveAvatarState.recommending;
    } catch (_) {
      moodStatus.value = RailStatus.error;
      avatarState.value = PaveAvatarState.error;
    }
  }

  /// Retry the mood rail after an error (keeps the current selection).
  Future<void> retryMood() async {
    final id = selectedMoodId.value;
    if (id != null) await _loadMoodRail(id);
  }

  MoodModel? get selectedMood => selectedMoodId.value == null
      ? null
      : seedMoodById(selectedMoodId.value!);

  Future<void> retryPicks() => _loadPicks();
  Future<void> retryTrending() => _loadTrending();
  Future<void> retryFantasy() => _loadFantasy();

  /// Call when returning to Home (e.g. after saving from another screen).
  void onResume() => _refreshSaved();

  @override
  void onClose() {
    dailyPicks.close();
    trending.close();
    fantasy.close();
    moodRail.close();
    savedPreview.close();
    picksStatus.close();
    trendingStatus.close();
    fantasyStatus.close();
    moodStatus.close();
    selectedMoodId.close();
    avatarState.close();
    savedVersion.close();
    super.onClose();
  }
}
