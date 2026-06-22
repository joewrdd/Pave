import 'package:pave/data/models/preferences/genre.dart';

/// Curated genres mapped to Open Library subject slugs for fetching rails.
const List<GenreModel> kSeedGenres = [
  GenreModel(id: 'fantasy', label: 'Fantasy', subject: 'fantasy', keywords: [
    'fantasy',
    'magic',
    'dragons',
    'epic',
  ]),
  GenreModel(
      id: 'scifi',
      label: 'Sci-Fi',
      subject: 'science_fiction',
      keywords: ['sci-fi', 'science fiction', 'space', 'future', 'dystopia']),
  GenreModel(id: 'fiction', label: 'Fiction', subject: 'fiction', keywords: [
    'fiction',
    'novel',
    'story',
  ]),
  GenreModel(
      id: 'romance',
      label: 'Romance',
      subject: 'romance',
      keywords: ['romance', 'love story']),
  GenreModel(
      id: 'mystery',
      label: 'Mystery',
      subject: 'mystery_and_detective_stories',
      keywords: ['mystery', 'thriller', 'crime', 'detective', 'whodunit']),
  GenreModel(
      id: 'self_growth',
      label: 'Self-Growth',
      subject: 'self-help',
      keywords: ['self-help', 'self growth', 'discipline', 'habits', 'productivity']),
  GenreModel(
      id: 'psychology',
      label: 'Psychology',
      subject: 'psychology',
      keywords: ['psychology', 'mind', 'behavior', 'brain']),
  GenreModel(
      id: 'business',
      label: 'Business',
      subject: 'business',
      keywords: ['business', 'startup', 'money', 'finance', 'entrepreneur']),
  GenreModel(
      id: 'history',
      label: 'History',
      subject: 'history',
      keywords: ['history', 'historical', 'past', 'war']),
  GenreModel(
      id: 'philosophy',
      label: 'Philosophy',
      subject: 'philosophy',
      keywords: ['philosophy', 'meaning', 'stoicism', 'ethics']),
];

GenreModel? seedGenreById(String id) {
  for (final g in kSeedGenres) {
    if (g.id == id) return g;
  }
  return null;
}
