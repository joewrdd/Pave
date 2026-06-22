import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/models/preferences/genre.dart';
import 'package:pave/data/models/preferences/mood.dart';
import 'package:pave/data/models/recommendations/book_recommendation.dart';
import 'package:pave/data/repositories/books/i_books_repository.dart';
import 'package:pave/data/repositories/preferences/reading_preferences_repository.dart';
import 'package:pave/data/seed/seed_books.dart';
import 'package:pave/data/seed/seed_genres.dart';
import 'package:pave/data/seed/seed_moods.dart';

/// Detected reading intent from a free-text message.
class ReadingIntent {
  const ReadingIntent({this.seedTopic, this.mood, this.genre, required this.query});
  final String? seedTopic;
  final MoodModel? mood;
  final GenreModel? genre;
  final String query;
}

/// Local recommender — no external AI. Infers intent from keywords, pulls
/// candidates from curated seed sets and/or Open Library, and attaches a short
/// human reason to each pick.
class RecommendationsRepository {
  RecommendationsRepository({
    required IBooksRepository books,
    required ReadingPreferencesRepository prefs,
  })  : _books = books,
        _prefs = prefs;

  final IBooksRepository _books;
  final ReadingPreferencesRepository _prefs;

  // Keyword → curated seed topic (highest-confidence answers).
  static const Map<String, List<String>> _topicKeywords = {
    'habits': ['atomic habits', 'habit', 'habits', 'productiv', 'deep work', 'tiny habits'],
    'cozy': ['cozy', 'cosy', 'comfort', 'wholesome', 'feel good', 'gentle', 'warm read'],
    'dark_fantasy': ['dark fantasy', 'grimdark', 'grim', 'gritty', 'dark fae', 'morally grey'],
    'discipline': ['discipline', 'disciplined', 'self-control', 'willpower', 'short book about'],
  };

  ReadingIntent detect(String message) {
    final m = message.toLowerCase();
    for (final entry in _topicKeywords.entries) {
      if (entry.value.any(m.contains)) {
        return ReadingIntent(seedTopic: entry.key, query: message);
      }
    }
    for (final mood in kSeedMoods) {
      if (mood.keywords.any(m.contains) || m.contains(mood.label.toLowerCase())) {
        return ReadingIntent(mood: mood, query: message);
      }
    }
    for (final genre in kSeedGenres) {
      if (genre.keywords.any(m.contains) || m.contains(genre.label.toLowerCase())) {
        return ReadingIntent(genre: genre, query: message);
      }
    }
    return ReadingIntent(query: message);
  }

  /// Main entry: recommendations for a free-text ask.
  Future<List<BookRecommendationModel>> recommend(String message, {int max = 4}) async {
    final intent = detect(message);
    List<BookModel> books;
    String base;
    String? matchedMoodId;

    if (intent.seedTopic != null) {
      books = List.of(kSeedBookSets[intent.seedTopic] ?? const []);
      base = _topicReason(intent.seedTopic!);
    } else if (intent.mood != null) {
      matchedMoodId = intent.mood!.id;
      books = await _fromSubjects(intent.mood!.subjects);
      base = 'Fits a ${intent.mood!.label.toLowerCase()} mood.';
    } else if (intent.genre != null) {
      books = await _safe(() => _books.bySubject(intent.genre!.subject, limit: max + 4));
      base = 'A strong ${intent.genre!.label.toLowerCase()} pick.';
    } else {
      books = await _safe(() => _books.search(message, limit: max + 4));
      base = 'This lines up with what you asked for.';
    }

    if (books.isEmpty) {
      books = List.of(kSeedTrending);
      base = 'A well-loved place to start.';
    }

    final picked = await _enrichCovers(books.take(max).toList());
    return picked
        .map((b) => BookRecommendationModel(
              book: b,
              reason: _reasonFor(b, base),
              matchedMoodId: matchedMoodId,
            ))
        .toList();
  }

  /// Home "Today's picks" — personalized by prefs, else trending.
  Future<List<BookRecommendationModel>> dailyPicks({int max = 6}) async {
    final p = _prefs.get();
    List<BookModel> books = const [];
    String base = 'Hand-picked for today.';

    if (p.favoriteMoodIds.isNotEmpty) {
      final mood = seedMoodById(p.favoriteMoodIds.first);
      if (mood != null) {
        books = await _fromSubjects(mood.subjects);
        base = 'Because you like ${mood.label.toLowerCase()} reads.';
      }
    }
    if (books.isEmpty && p.favoriteGenreIds.isNotEmpty) {
      final genre = seedGenreById(p.favoriteGenreIds.first);
      if (genre != null) {
        books = await _safe(() => _books.bySubject(genre.subject, limit: max + 4));
        base = 'Because you like ${genre.label.toLowerCase()}.';
      }
    }
    if (books.isEmpty) {
      books = await _safe(() => _books.trending(limit: max + 4));
    }
    if (books.isEmpty) books = List.of(kSeedTrending);

    final picked = await _enrichCovers(books.take(max).toList());
    return picked
        .map((b) => BookRecommendationModel(book: b, reason: _reasonFor(b, base)))
        .toList();
  }

  Future<List<BookModel>> forMood(String moodId, {int max = 12}) async {
    final mood = seedMoodById(moodId);
    if (mood == null) return const [];
    final books = await _fromSubjects(mood.subjects, limit: max);
    return _enrichCovers(books.take(max).toList());
  }

  Future<List<BookModel>> forGenre(String genreId, {int max = 12}) async {
    final genre = seedGenreById(genreId);
    if (genre == null) return const [];
    final books = await _safe(() => _books.bySubject(genre.subject, limit: max));
    return books.take(max).toList();
  }

  // ── helpers ──────────────────────────────────────────────────────────
  Future<List<BookModel>> _fromSubjects(List<String> subjects, {int limit = 12}) async {
    for (final s in subjects) {
      final r = await _safe(() => _books.bySubject(s, limit: limit));
      if (r.isNotEmpty) return r;
    }
    return const [];
  }

  Future<List<T>> _safe<T>(Future<List<T>> Function() fn) async {
    try {
      return await fn();
    } catch (_) {
      return const [];
    }
  }

  /// Seed books have no cover — fetch one from Open Library, best-effort.
  Future<List<BookModel>> _enrichCovers(List<BookModel> books) async {
    final futures = books.map((b) async {
      if (b.hasCover) return b;
      final url = await _books.coverForTitle(
        b.title,
        author: b.authors.isNotEmpty ? b.authors.first : null,
      );
      return url != null ? b.copyWith(coverUrl: url, thumbnailUrl: url) : b;
    });
    return Future.wait(futures);
  }

  String _topicReason(String topic) => switch (topic) {
        'habits' =>
          'Practical and focused, without feeling too dense, just like you asked.',
        'cozy' => 'Low stakes and warm. A comfort read.',
        'dark_fantasy' => 'Gritty, morally grey, and unputdownable.',
        'discipline' => 'Short, sharp, and motivating. Read it in a sitting.',
        _ => 'A great match for your taste.',
      };

  String _reasonFor(BookModel b, String base) {
    final cat = b.primaryCategory;
    if (cat != null) {
      return '$base $cat done well.';
    }
    return base;
  }
}
