import 'package:dio/dio.dart';

import 'package:pave/data/core/http_service.dart';
import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/repositories/books/i_books_repository.dart';
import 'package:pave/infra/cache/local_cache_service.dart';
import 'package:pave/infra/logging/logger.dart';

/// Open Library implementation. Hits absolute `openlibrary.org` URLs through
/// the template's [HttpService] with `skipAuth` (Dio ignores baseUrl for full
/// URLs; the parser falls back to raw JSON, which we adapt to [BookModel]).
/// Errors stay typed [AppException] from the interceptor chain.
class PublicBooksRepository implements IBooksRepository {
  PublicBooksRepository({required HttpService httpService, ILocalCacheService? cache})
      : _http = httpService,
        _cache = cache;

  final HttpService _http;
  final ILocalCacheService? _cache;

  static const _base = 'https://openlibrary.org';
  static const _cacheBox = 'books_cache';
  static final _publicOpts = Options(extra: const {'skipAuth': true});

  static const _searchFields =
      'key,title,subtitle,author_name,cover_i,first_publish_year,'
      'ratings_average,ratings_count,number_of_pages_median,subject';

  @override
  Future<List<BookModel>> search(String query, {int limit = 20, int offset = 0}) async {
    if (query.trim().isEmpty) return const [];
    final resp = await _http.get(
      '$_base/search.json',
      queryParameters: {
        'q': query,
        'limit': limit,
        'offset': offset,
        'fields': _searchFields,
      },
      options: _publicOpts,
    );
    return _docsToBooks(resp, 'docs');
  }

  @override
  Future<List<BookModel>> trending({int limit = 20}) =>
      _cachedList('trending_$limit', () async {
        final resp = await _http.get(
          '$_base/trending/daily.json',
          queryParameters: {'limit': limit},
          options: _publicOpts,
        );
        return _docsToBooks(resp, 'works');
      });

  @override
  Future<List<BookModel>> bySubject(String subject, {int limit = 20}) =>
      _cachedList('subject_${subject}_$limit', () async {
        final resp = await _http.get(
          '$_base/subjects/$subject.json',
          queryParameters: {'limit': limit},
          options: _publicOpts,
        );
        return _docsToBooks(resp, 'works');
      });

  @override
  Future<BookModel> details(BookModel book) async {
    var enriched = book;
    final workId = book.id; // e.g. /works/OL...W
    if (!workId.startsWith('/works/')) return book; // seed book — no OL id
    try {
      final work = await _http.get('$_base$workId.json', options: _publicOpts);
      if (work is Map) {
        enriched = enriched.mergeOpenLibraryWork(Map<String, dynamic>.from(work));
      }
    } catch (e) {
      Log.warning('details() work fetch failed: $e', 'PublicBooksRepository');
    }
    try {
      final ratings =
          await _http.get('$_base$workId/ratings.json', options: _publicOpts);
      if (ratings is Map && ratings['summary'] is Map) {
        final s = ratings['summary'] as Map;
        enriched = enriched.copyWith(
          averageRating: (s['average'] as num?)?.toDouble(),
          ratingsCount: s['count'] as int?,
        );
      }
    } catch (_) {
      // ratings are optional
    }
    return enriched;
  }

  @override
  Future<List<BookModel>> similar(BookModel book, {int limit = 8}) async {
    final seed = book.categories.isNotEmpty
        ? book.categories.first
        : (book.authors.isNotEmpty ? book.authors.first : book.title);
    final results = await search(seed, limit: limit + 4);
    return results.where((b) => b.id != book.id).take(limit).toList();
  }

  @override
  Future<String?> coverForTitle(String title, {String? author}) async {
    try {
      final q = author != null ? '$title $author' : title;
      final results = await search(q, limit: 1);
      return results.isNotEmpty ? results.first.bestCover : null;
    } catch (_) {
      return null;
    }
  }

  // ── helpers ──────────────────────────────────────────────────────────
  List<BookModel> _docsToBooks(dynamic resp, String listKey) {
    final list = (resp is Map ? resp[listKey] : null) as List? ?? const [];
    return list
        .whereType<Map<dynamic, dynamic>>()
        .map((d) => BookModel.fromOpenLibraryDoc(Map<String, dynamic>.from(d)))
        .where((b) => b.title.isNotEmpty)
        .toList();
  }

  Future<List<BookModel>> _cachedList(
    String key,
    Future<List<BookModel>> Function() fetch, {
    Duration ttl = const Duration(hours: 6),
  }) async {
    final cache = _cache;
    if (cache != null) {
      try {
        await cache.openBox(_cacheBox);
        final hit = cache.get<dynamic>(_cacheBox, key);
        if (hit is List && hit.isNotEmpty) {
          return hit
              .whereType<Map<dynamic, dynamic>>()
              .map((m) => BookModel.fromJson(Map<String, dynamic>.from(m)))
              .toList();
        }
      } catch (_) {
        // cache miss / unavailable — fall through to network
      }
    }
    final fresh = await fetch();
    if (cache != null && fresh.isNotEmpty) {
      try {
        await cache.openBox(_cacheBox);
        await cache.put(
          _cacheBox,
          key,
          fresh.map((b) => b.toJson()).toList(),
          ttl: ttl,
        );
      } catch (_) {
        // caching is best-effort
      }
    }
    return fresh;
  }
}
