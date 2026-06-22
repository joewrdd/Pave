import 'package:pave/data/models/profile/local_profile.dart';
import 'package:pave/utils/local_storage/storage.dart';

/// Local-only personalization (display-name + avatar accent overrides). Stored
/// on-device; never synced (Pave has no user backend).
class LocalProfileRepository {
  LocalProfileRepository(this._storage);

  final LocalStorage _storage;
  static const _key = 'local_profile';

  LocalProfile get() {
    final raw = _storage.readData<dynamic>(_key);
    if (raw is Map) {
      return LocalProfile.fromJson(Map<String, dynamic>.from(raw));
    }
    return LocalProfile.empty;
  }

  Future<void> save(LocalProfile profile) =>
      _storage.saveData(_key, profile.toJson());

  Future<void> update(LocalProfile Function(LocalProfile current) f) =>
      save(f(get()));

  Future<void> clear() => _storage.removeData(_key);
}
