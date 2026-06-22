import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/models/preferences/reading_preferences.dart';

/// One step on the road to a fully-attuned reader profile. Each completed step
/// raises the completion meter and can unlock a surface.
class ProfileStep {
  const ProfileStep({
    required this.id,
    required this.label,
    required this.done,
    required this.hint,
  });

  final String id;
  final String label;
  final bool done;

  /// Call-to-action shown while the step is incomplete.
  final String hint;
}

/// The progression a reader makes as Pave learns them. Drives the completion
/// meter, the tier name, and the next nudge.
class ProfileProgress {
  const ProfileProgress({
    required this.steps,
    required this.completed,
    required this.fraction,
    required this.tier,
    required this.nextHint,
  });

  final List<ProfileStep> steps;
  final int completed;
  final double fraction; // 0..1
  final String tier;
  final String? nextHint;

  int get total => steps.length;
}

const int _kGenresTarget = 3;
const int _kMoodsTarget = 2;
const int _kSavedTarget = 5;

/// Computes the reader's profile progression from local signals.
ProfileProgress computeProfileProgress({
  required List<BookModel> savedBooks,
  required UserReadingPreferenceModel prefs,
}) {
  final steps = <ProfileStep>[
    ProfileStep(
      id: 'genres',
      label: 'Pick $_kGenresTarget favorite genres',
      done: prefs.favoriteGenreIds.length >= _kGenresTarget,
      hint:
          'Choose ${_kGenresTarget - prefs.favoriteGenreIds.length} more genre'
          '${_kGenresTarget - prefs.favoriteGenreIds.length == 1 ? '' : 's'} you love',
    ),
    ProfileStep(
      id: 'moods',
      label: 'Pick $_kMoodsTarget reading moods',
      done: prefs.favoriteMoodIds.length >= _kMoodsTarget,
      hint: 'Tell Pave the moods you read for',
    ),
    ProfileStep(
      id: 'saved',
      label: 'Save $_kSavedTarget books',
      done: savedBooks.length >= _kSavedTarget,
      hint: savedBooks.isEmpty
          ? 'Save your first book to begin your shelf'
          : 'Save ${_kSavedTarget - savedBooks.length} more to reveal your Reader DNA',
    ),
    ProfileStep(
      id: 'goal',
      label: 'Set a reading intention',
      done: prefs.readingGoal != null,
      hint: 'Set what you want to read more of',
    ),
  ];

  final completed = steps.where((s) => s.done).length;
  final fraction = steps.isEmpty ? 0.0 : completed / steps.length;

  final tier = switch (fraction) {
    >= 1.0 => 'Fully Attuned',
    >= 0.6 => 'Known',
    >= 0.3 => 'Acquainted',
    _ => 'New Reader',
  };

  final next = steps.where((s) => !s.done).map((s) => s.hint).cast<String?>();
  final nextHint = next.isEmpty ? null : next.first;

  return ProfileProgress(
    steps: steps,
    completed: completed,
    fraction: fraction,
    tier: tier,
    nextHint: nextHint,
  );
}
