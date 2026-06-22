import 'package:pave/data/models/preferences/reading_preferences.dart';
import 'package:pave/utils/local_storage/storage.dart';

/// Local-only reading preferences (favorite genres/moods, goal, budget).
class ReadingPreferencesRepository {
  ReadingPreferencesRepository(this._storage);

  final LocalStorage _storage;
  static const _key = 'reading_prefs';

  UserReadingPreferenceModel get() {
    final raw = _storage.readData<dynamic>(_key);
    if (raw is Map) {
      return UserReadingPreferenceModel.fromJson(
          Map<String, dynamic>.from(raw));
    }
    return UserReadingPreferenceModel.empty;
  }

  Future<void> save(UserReadingPreferenceModel prefs) =>
      _storage.saveData(_key, prefs.toJson());

  Future<void> update(
    UserReadingPreferenceModel Function(UserReadingPreferenceModel current) f,
  ) =>
      save(f(get()));

  Future<void> toggleGenre(String genreId) => update((p) {
        final ids = [...p.favoriteGenreIds];
        ids.contains(genreId) ? ids.remove(genreId) : ids.add(genreId);
        return p.copyWith(favoriteGenreIds: ids);
      });

  Future<void> toggleMood(String moodId) => update((p) {
        final ids = [...p.favoriteMoodIds];
        ids.contains(moodId) ? ids.remove(moodId) : ids.add(moodId);
        return p.copyWith(favoriteMoodIds: ids);
      });
}
