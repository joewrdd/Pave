import 'package:flutter/foundation.dart';

/// App-owned book model. UI binds to THIS, never to a raw API shape.
///
/// Built from Open Library responses via the `fromOpenLibrary*` adapters, or
/// from local seed/cache JSON via [fromJson]. Open Library provides no price,
/// so [price]/[currencyCode] only come from local seed data.
@immutable
class BookModel {
  const BookModel({
    required this.id,
    required this.title,
    this.subtitle,
    this.authors = const [],
    this.description,
    this.thumbnailUrl,
    this.coverUrl,
    this.categories = const [],
    this.averageRating,
    this.ratingsCount,
    this.pageCount,
    this.publishedDate,
    this.publisher,
    this.previewLink,
    this.infoLink,
    this.price,
    this.currencyCode,
    this.source = 'open_library',
  });

  /// Open Library work key, e.g. `/works/OL45804W`.
  final String id;
  final String title;
  final String? subtitle;
  final List<String> authors;
  final String? description;
  final String? thumbnailUrl;
  final String? coverUrl;
  final List<String> categories;
  final double? averageRating;
  final int? ratingsCount;
  final int? pageCount;
  final String? publishedDate;
  final String? publisher;
  final String? previewLink;
  final String? infoLink;
  final double? price;
  final String? currencyCode;
  final String source;

  String get authorLine => authors.isEmpty ? 'Unknown author' : authors.join(', ');
  bool get hasCover => (coverUrl ?? thumbnailUrl)?.isNotEmpty ?? false;
  String? get bestCover => coverUrl ?? thumbnailUrl;
  bool get hasPrice => price != null;

  /// Human-readable category (Open Library subjects can be slugs like
  /// `science_fiction` or `self-help`).
  static String formatCategory(String c) => c
      .replaceAll(RegExp('[_-]'), ' ')
      .trim()
      .split(RegExp(r'\s+'))
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  List<String> get displayCategories =>
      categories.map(formatCategory).toList();

  String? get primaryCategory =>
      categories.isEmpty ? null : formatCategory(categories.first);

  // ── Open Library adapters ────────────────────────────────────────────
  static const _coverBase = 'https://covers.openlibrary.org/b/id';
  static const _olBase = 'https://openlibrary.org';

  static String coverFromId(int id, {String size = 'L'}) =>
      '$_coverBase/$id-$size.jpg';

  /// A search doc (`/search.json`), trending work, or subject work. These
  /// shapes vary slightly (cover_i vs cover_id, author_name vs authors[].name),
  /// so we read defensively.
  factory BookModel.fromOpenLibraryDoc(Map<String, dynamic> json) {
    final key = (json['key'] as String?) ?? '';
    final coverId = (json['cover_i'] ?? json['cover_id']) as int?;

    final authors = <String>[];
    if (json['author_name'] is List) {
      authors.addAll((json['author_name'] as List).whereType<String>());
    } else if (json['authors'] is List) {
      for (final a in json['authors'] as List) {
        if (a is Map && a['name'] is String) authors.add(a['name'] as String);
      }
    }

    final subjects = (json['subject'] as List?)?.whereType<String>().toList() ??
        const <String>[];

    return BookModel(
      id: key,
      title: (json['title'] as String?) ?? 'Untitled',
      subtitle: json['subtitle'] as String?,
      authors: authors,
      thumbnailUrl: coverId != null ? coverFromId(coverId, size: 'M') : null,
      coverUrl: coverId != null ? coverFromId(coverId) : null,
      categories: subjects.take(4).toList(),
      averageRating: (json['ratings_average'] as num?)?.toDouble(),
      ratingsCount: json['ratings_count'] as int?,
      pageCount: json['number_of_pages_median'] as int?,
      publishedDate: (json['first_publish_year'])?.toString(),
      infoLink: key.isNotEmpty ? '$_olBase$key' : null,
    );
  }

  /// A work-details document (`/works/{id}.json`) — merges richer fields onto
  /// an existing book (description, subjects, covers).
  BookModel mergeOpenLibraryWork(Map<String, dynamic> json) {
    String? desc;
    final raw = json['description'];
    if (raw is String) {
      desc = raw;
    } else if (raw is Map && raw['value'] is String) {
      desc = raw['value'] as String;
    }
    final subjects =
        (json['subjects'] as List?)?.whereType<String>().toList();
    final covers = (json['covers'] as List?)?.whereType<int>().toList();

    return copyWith(
      description: desc ?? description,
      categories: (subjects != null && subjects.isNotEmpty)
          ? subjects.take(6).toList()
          : categories,
      coverUrl: (coverUrl == null && covers != null && covers.isNotEmpty)
          ? coverFromId(covers.first)
          : coverUrl,
    );
  }

  // ── Local cache / seed JSON ──────────────────────────────────────────
  factory BookModel.fromJson(Map<String, dynamic> json) => BookModel(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String?,
        authors:
            (json['authors'] as List?)?.whereType<String>().toList() ?? const [],
        description: json['description'] as String?,
        thumbnailUrl: json['thumbnailUrl'] as String?,
        coverUrl: json['coverUrl'] as String?,
        categories: (json['categories'] as List?)?.whereType<String>().toList() ??
            const [],
        averageRating: (json['averageRating'] as num?)?.toDouble(),
        ratingsCount: json['ratingsCount'] as int?,
        pageCount: json['pageCount'] as int?,
        publishedDate: json['publishedDate'] as String?,
        publisher: json['publisher'] as String?,
        previewLink: json['previewLink'] as String?,
        infoLink: json['infoLink'] as String?,
        price: (json['price'] as num?)?.toDouble(),
        currencyCode: json['currencyCode'] as String?,
        source: (json['source'] as String?) ?? 'open_library',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'authors': authors,
        'description': description,
        'thumbnailUrl': thumbnailUrl,
        'coverUrl': coverUrl,
        'categories': categories,
        'averageRating': averageRating,
        'ratingsCount': ratingsCount,
        'pageCount': pageCount,
        'publishedDate': publishedDate,
        'publisher': publisher,
        'previewLink': previewLink,
        'infoLink': infoLink,
        'price': price,
        'currencyCode': currencyCode,
        'source': source,
      };

  BookModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    List<String>? authors,
    String? description,
    String? thumbnailUrl,
    String? coverUrl,
    List<String>? categories,
    double? averageRating,
    int? ratingsCount,
    int? pageCount,
    String? publishedDate,
    String? publisher,
    String? previewLink,
    String? infoLink,
    double? price,
    String? currencyCode,
    String? source,
  }) =>
      BookModel(
        id: id ?? this.id,
        title: title ?? this.title,
        subtitle: subtitle ?? this.subtitle,
        authors: authors ?? this.authors,
        description: description ?? this.description,
        thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
        coverUrl: coverUrl ?? this.coverUrl,
        categories: categories ?? this.categories,
        averageRating: averageRating ?? this.averageRating,
        ratingsCount: ratingsCount ?? this.ratingsCount,
        pageCount: pageCount ?? this.pageCount,
        publishedDate: publishedDate ?? this.publishedDate,
        publisher: publisher ?? this.publisher,
        previewLink: previewLink ?? this.previewLink,
        infoLink: infoLink ?? this.infoLink,
        price: price ?? this.price,
        currencyCode: currencyCode ?? this.currencyCode,
        source: source ?? this.source,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is BookModel && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
