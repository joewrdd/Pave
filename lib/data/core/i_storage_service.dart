/// Storage abstraction for sensitive string data (tokens, encryption keys).
///
/// Default implementation: [SecureStorageService] (flutter_secure_storage).
/// For tokens specifically, use `TokenManager` rather than calling token
/// methods directly on this service — TokenManager is the single source of
/// truth for authentication tokens.
abstract class IStorageService {
  Future<void> save(String key, String value);
  Future<String?> get(String key);
  Future<void> remove(String key);
  Future<void> clear();
  Future<bool> containsKey(String key);
}
