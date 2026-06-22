import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/models/preferences/genre.dart';
import 'package:pave/data/models/preferences/mood.dart';
import 'package:pave/data/models/preferences/reading_preferences.dart';
import 'package:pave/data/models/profile/local_profile.dart';
import 'package:pave/data/repositories/preferences/reading_preferences_repository.dart';
import 'package:pave/data/repositories/profile/local_profile_repository.dart';
import 'package:pave/data/repositories/saved_books/saved_books_repository.dart';
import 'package:pave/data/seed/seed_genres.dart';
import 'package:pave/data/seed/seed_moods.dart';
import 'package:pave/data/shared/controller/base_controller.dart';
import 'package:pave/routes/routes.dart';
import 'package:pave/ui/navigation/controller/nav_controller.dart';
import 'package:pave/ui/profile/logic/reader_dna.dart';
import 'package:pave/ui/profile/logic/reader_progress.dart';
import 'package:pave/ui/profile/screens/account_screen.dart';
import 'package:pave/ui/shared/widgets/pave_confetti.dart';
import 'package:pave/utils/constants/colors.dart';

/// Drives the Profile — the reader's identity surface. Everything is derived
/// locally from saved books + preferences (the account is just the key that
/// unlocks it). Recomputes whenever sign-in state changes or the user lands on
/// the Profile tab, so saves made elsewhere are reflected.
class ProfileController extends BaseController {
  ProfileController({
    required SavedBooksRepository saved,
    required ReadingPreferencesRepository prefs,
    required LocalProfileRepository local,
  })  : _saved = saved,
        _prefs = prefs,
        _local = local;

  final SavedBooksRepository _saved;
  final ReadingPreferencesRepository _prefs;
  final LocalProfileRepository _local;

  static const int profileTabIndex = 3;

  /// Bumps on any change so the screen's [Obx] re-reads derived state.
  final RxInt version = 0.obs;

  List<BookModel> _savedBooks = const [];
  UserReadingPreferenceModel _prefsCache = UserReadingPreferenceModel.empty;
  LocalProfile _localCache = LocalProfile.empty;
  String _prevTier = '';
  ReaderDna _dna = const ReaderDna(
    facets: [],
    seed: 0,
    archetype: ReaderArchetype.forming,
    savedCount: 0,
    genresExplored: 0,
    moodsExplored: 0,
    signature: 'PAVE·0000',
  );
  ProfileProgress _progress = const ProfileProgress(
    steps: [],
    completed: 0,
    fraction: 0,
    tier: 'New Reader',
    nextHint: null,
  );

  // ── Reactive read surface ──────────────────────────────────────────────
  bool get signedIn => isLoggedIn;

  /// Local override wins over the account name (personalized on-device).
  String get displayName =>
      _localCache.displayName?.trim().isNotEmpty == true
          ? _localCache.displayName!.trim()
          : (currentUser?.name ?? 'Reader');
  String? get email => currentUser?.email;
  String? get avatarUrl => currentUser?.image;

  /// Chosen identity accent for the avatar (falls back to signature neon).
  Color get accent => _localCache.accentColor != null
      ? Color(_localCache.accentColor!)
      : ConstantColors.neonVolt;

  List<BookModel> get savedBooks => _savedBooks;
  int get savedCount => _savedBooks.length;
  ReaderDna get dna => _dna;
  ProfileProgress get progress => _progress;

  List<GenreModel> get genres => kSeedGenres;
  List<MoodModel> get moods => kSeedMoods;
  Set<String> get favoriteGenreIds => _prefsCache.favoriteGenreIds.toSet();
  Set<String> get favoriteMoodIds => _prefsCache.favoriteMoodIds.toSet();
  String? get readingGoal => _prefsCache.readingGoal;

  /// How fully the Reader DNA has resolved (0..1) and whether it's still locked.
  double get dnaResolve => (savedCount / kDnaRevealThreshold).clamp(0.0, 1.0);
  bool get dnaLocked => savedCount < kDnaRevealThreshold;
  int get dnaSavesRemaining =>
      (kDnaRevealThreshold - savedCount).clamp(0, kDnaRevealThreshold);

  /// Curated reading intentions for the "set an intention" step.
  static const List<String> intentions = [
    'Read more fiction',
    'Build better habits',
    'Finish a series',
    'Learn something new',
    'Slow, calming reads',
    'Just for fun',
  ];

  @override
  void onInit() {
    super.onInit();
    _recompute();
    // React to login/logout and to landing on the Profile tab.
    ever<bool>(userSession.isLoggedInStream, (_) => _recompute());
    if (Get.isRegistered<NavigationController>()) {
      ever<int>(Get.find<NavigationController>().selectedIndex, (i) {
        if (i == profileTabIndex) _recompute();
      });
    }
  }

  void reload() => _recompute();

  void _recompute() {
    _savedBooks = isLoggedIn ? _saved.savedBooks() : const [];
    _prefsCache = _prefs.get();
    _localCache = _local.get();
    final key = currentUser?.id ?? 'guest';
    _dna = computeReaderDna(
      savedBooks: _savedBooks,
      prefs: _prefsCache,
      userKey: key,
    );
    _progress = computeProfileProgress(
      savedBooks: _savedBooks,
      prefs: _prefsCache,
    );
    // Celebrate reaching the final tier (only the transition, not the steady
    // state on load).
    if (_prevTier.isNotEmpty &&
        _prevTier != 'Fully Attuned' &&
        _progress.tier == 'Fully Attuned') {
      PaveConfetti.burst();
    }
    _prevTier = _progress.tier;
    version.value++;
  }

  Future<void> toggleGenre(String id) async {
    await _prefs.toggleGenre(id);
    _recompute();
  }

  Future<void> toggleMood(String id) async {
    await _prefs.toggleMood(id);
    _recompute();
  }

  Future<void> setIntention(String? goal) async {
    final next = readingGoal == goal ? null : goal;
    await _prefs.update((c) => c.copyWith(readingGoal: next));
    _recompute();
  }

  Future<void> unsave(BookModel book) async {
    await _saved.remove(book.id);
    _recompute();
  }

  void openBook(BookModel book) =>
      Get.toNamed<dynamic>(CustomRoutes.bookDetails, arguments: book);

  /// Opens the account editor (name/avatar). Reloads on return.
  Future<void> openAccount() async {
    await Get.to<void>(() => const AccountScreen());
    _recompute();
  }

  /// Opens Settings (Edit profile, preferences, legal, logout). Reloads on
  /// return so edits made via "Edit profile" are reflected.
  Future<void> openSettings() async {
    await Get.toNamed<void>(CustomRoutes.settings);
    _recompute();
  }

  /// Jump to Discover so the reader can find something to save.
  void browseToSave() {
    if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>().selectedIndex.value = 1;
    }
  }

  Future<void> signOut() async {
    await userSession.logout();
    _recompute();
  }

  @override
  void onClose() {
    version.close();
    super.onClose();
  }
}
