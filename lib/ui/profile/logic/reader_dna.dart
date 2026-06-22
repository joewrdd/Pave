import 'package:flutter/painting.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/models/preferences/reading_preferences.dart';
import 'package:pave/data/seed/seed_genres.dart';
import 'package:pave/data/seed/seed_moods.dart';
import 'package:pave/utils/constants/colors.dart';

/// One weighted strand of a reader's taste — a mood facet (which carries a
/// bloom hue) plus how strongly the reader leans into it.
class ReaderFacet {
  const ReaderFacet({
    required this.id,
    required this.label,
    required this.color,
    required this.weight,
  });

  final String id;
  final String label;
  final Color color;
  final double weight; // normalized 0..1 within the DNA
}

/// The poetic identity Pave assigns from a reader's dominant taste.
class ReaderArchetype {
  const ReaderArchetype({
    required this.name,
    required this.tagline,
    required this.accent,
  });

  final String name;
  final String tagline;
  final Color accent;

  /// The "still learning" placeholder, shown before Pave has enough signal.
  static const forming = ReaderArchetype(
    name: 'The Uncharted',
    tagline: 'Pave is still mapping your taste.',
    accent: ConstantColors.neonVolt,
  );
}

/// A reader's generative taste signature — the facets that compose it, a stable
/// seed that drives the unique visual, the assigned archetype, and the raw
/// counts behind it. Recomputed from local saved books + preferences; it shifts
/// as the shelf grows, so the signature is alive.
class ReaderDna {
  const ReaderDna({
    required this.facets,
    required this.seed,
    required this.archetype,
    required this.savedCount,
    required this.genresExplored,
    required this.moodsExplored,
    required this.signature,
  });

  final List<ReaderFacet> facets; // dominant first
  final int seed;
  final ReaderArchetype archetype;
  final int savedCount;
  final int genresExplored;
  final int moodsExplored;

  /// A short collectible serial derived from the seed, e.g. `PAVE·7F3A`.
  final String signature;

  /// True once there's enough signal to resolve a real identity (not forming).
  bool get isFormed => facets.isNotEmpty;

  /// The colors that paint the signature (dominant facets, neon fallback).
  List<Color> get palette => facets.isEmpty
      ? const [ConstantColors.neonVolt]
      : facets.take(4).map((f) => f.color).toList();

  Color get accent => archetype.accent;
}

/// Number of saved books before the Reader DNA fully resolves (un-blurs).
const int kDnaRevealThreshold = 5;

/// Archetype lookup keyed by the dominant mood facet. A couple of poetic names
/// per the ClickHouse-meets-companion voice.
const Map<String, ReaderArchetype> _archetypeByMood = {
  'cozy': ReaderArchetype(
    name: 'The Hearthkeeper',
    tagline: 'Warmth over noise. You read to feel held.',
    accent: Color(0xFFFFB347),
  ),
  'dark': ReaderArchetype(
    name: 'The Shadowwalker',
    tagline: 'Drawn to the grim, the gothic, the morally grey.',
    accent: Color(0xFF8B5CF6),
  ),
  'focus': ReaderArchetype(
    name: 'The Systems Builder',
    tagline: 'You read to sharpen, build, and become.',
    accent: Color(0xFFB6FF3C),
  ),
  'calm': ReaderArchetype(
    name: 'The Still Mind',
    tagline: 'Slow, quiet, unhurried pages.',
    accent: Color(0xFF19E3B1),
  ),
  'adventurous': ReaderArchetype(
    name: 'The Voyager',
    tagline: 'Always one quest from the next.',
    accent: Color(0xFF38E1FF),
  ),
  'romantic': ReaderArchetype(
    name: 'The Tender Heart',
    tagline: 'You read for the ache and the swoon.',
    accent: Color(0xFFE879F9),
  ),
  'curious': ReaderArchetype(
    name: 'The Seeker',
    tagline: 'Forever chasing the next big idea.',
    accent: Color(0xFFFAFF69),
  ),
  'reflective': ReaderArchetype(
    name: 'The Quiet Philosopher',
    tagline: 'Thoughtful, wistful, and deep.',
    accent: Color(0xFF8AB0FF),
  ),
};

const ReaderArchetype _nomad = ReaderArchetype(
  name: 'The Genre Nomad',
  tagline: 'Untethered to any single shelf.',
  accent: ConstantColors.neonVolt,
);

/// Builds a reader's DNA from their local saved books + preferences. Pure and
/// deterministic — the same inputs always yield the same signature.
ReaderDna computeReaderDna({
  required List<BookModel> savedBooks,
  required UserReadingPreferenceModel prefs,
  required String userKey,
}) {
  // Score each mood facet from saved-book categories (keyword/subject match)
  // plus an explicit boost for favorited moods, and a fold-in from favorited
  // genres whose keywords overlap a mood.
  final scores = <String, double>{};
  for (final mood in kSeedMoods) {
    scores[mood.id] = 0;
  }

  String norm(String s) => s.toLowerCase().replaceAll('_', ' ').trim();

  final savedCategories = <String>[
    for (final b in savedBooks) ...b.categories.map(norm),
  ];

  for (final mood in kSeedMoods) {
    final needles = {...mood.keywords.map(norm), ...mood.subjects.map(norm)};
    for (final cat in savedCategories) {
      if (needles.any((n) => cat.contains(n) || n.contains(cat))) {
        scores[mood.id] = scores[mood.id]! + 1.0;
      }
    }
  }

  // Explicit mood favorites are a strong, direct signal.
  for (final moodId in prefs.favoriteMoodIds) {
    if (scores.containsKey(moodId)) {
      scores[moodId] = scores[moodId]! + 2.5;
    }
  }

  // Favorited genres fold into any mood that shares a keyword.
  for (final genreId in prefs.favoriteGenreIds) {
    final genre = seedGenreById(genreId);
    if (genre == null) continue;
    final gKeys = genre.keywords.map(norm).toSet();
    for (final mood in kSeedMoods) {
      final mKeys = {...mood.keywords.map(norm), ...mood.subjects.map(norm)};
      if (gKeys.intersection(mKeys).isNotEmpty) {
        scores[mood.id] = scores[mood.id]! + 1.2;
      }
    }
  }

  final ranked = scores.entries.where((e) => e.value > 0).toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final total = ranked.fold<double>(0, (s, e) => s + e.value);
  final facets = <ReaderFacet>[
    for (final e in ranked)
      ReaderFacet(
        id: e.key,
        label: seedMoodById(e.key)!.label,
        color: seedMoodById(e.key)!.seed,
        weight: total == 0 ? 0 : e.value / total,
      ),
  ];

  // Archetype: dominant facet, unless the top two are near-tied → Nomad.
  ReaderArchetype archetype;
  if (facets.isEmpty) {
    archetype = ReaderArchetype.forming;
  } else if (facets.length >= 2 &&
      (facets[0].weight - facets[1].weight).abs() < 0.06) {
    archetype = _nomad;
  } else {
    archetype = _archetypeByMood[facets.first.id] ?? _nomad;
  }

  final genresExplored = prefs.favoriteGenreIds.length;
  final moodsExplored = prefs.favoriteMoodIds.length;

  // Stable seed from the identity + taste shape + shelf size. No RNG — the
  // signature is reproducible and evolves only as the inputs evolve.
  var seed = userKey.hashCode & 0x7fffffff;
  seed = seed ^ (savedBooks.length * 2654435761).toUnsigned(31);
  for (var i = 0; i < facets.length; i++) {
    seed = seed ^ ((facets[i].id.hashCode + i * 40503) & 0x7fffffff);
  }
  seed &= 0x7fffffff;

  final hex = (seed & 0xFFFF).toRadixString(16).toUpperCase().padLeft(4, '0');

  return ReaderDna(
    facets: facets,
    seed: seed,
    archetype: archetype,
    savedCount: savedBooks.length,
    genresExplored: genresExplored,
    moodsExplored: moodsExplored,
    signature: 'PAVE·$hex',
  );
}
