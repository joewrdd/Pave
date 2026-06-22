import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'i_storage_service.dart';

/// Secure storage backed by flutter_secure_storage:
///   - iOS: Keychain (`first_unlock` accessibility — readable after first unlock).
///   - Android: EncryptedSharedPreferences (AES-256 GCM keys via Keystore).
class SecureStorageService implements IStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  @override
  Future<void> save(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  @override
  Future<String?> get(String key) => _storage.read(key: key);

  @override
  Future<void> remove(String key) => _storage.delete(key: key);

  @override
  Future<void> clear() => _storage.deleteAll();

  @override
  Future<bool> containsKey(String key) => _storage.containsKey(key: key);
}
