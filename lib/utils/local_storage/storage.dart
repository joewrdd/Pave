import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

/// Simple key-value local storage wrapper around GetStorage.
///
/// For sensitive data (tokens, encryption keys) use
/// `data/core/secure_storage_services.dart` instead.
/// For object cache with TTL use `infra/cache/local_cache_service.dart`.
class LocalStorage {
  late final GetStorage _storage;

  static LocalStorage? _instance;
  static Completer<void>? _initCompleter;
  static bool _isInitialized = false;

  LocalStorage._internal(GetStorage storage) : _storage = storage;

  static LocalStorage? get instanceOrNull => _instance;

  factory LocalStorage.instance() {
    if (!_isInitialized || _instance == null) {
      throw StateError(
        'LocalStorage not initialized. Call LocalStorage.init() in main.dart '
        'before any access.',
      );
    }
    return _instance!;
  }

  static LocalStorage? tryInstance() => _isInitialized ? _instance : null;

  static bool get isInitialized => _isInitialized;

  static Future<void> init(String bucketName) async {
    if (_isInitialized && _instance != null) return;
    if (_initCompleter != null) {
      await _initCompleter!.future;
      return;
    }

    _initCompleter = Completer<void>();
    try {
      await GetStorage.init(bucketName);
      _instance = LocalStorage._internal(GetStorage(bucketName));
      _isInitialized = true;
      if (kDebugMode) {
        debugPrint('[LocalStorage] Initialized with bucket: $bucketName');
      }
      _initCompleter!.complete();
    } catch (e) {
      _initCompleter!.completeError(e);
      _initCompleter = null;
      rethrow;
    }
  }

  @visibleForTesting
  static void resetForTesting() {
    _instance = null;
    _isInitialized = false;
    _initCompleter = null;
  }

  static Future<LocalStorage> ensureInitialized() async {
    if (_initCompleter != null) await _initCompleter!.future;
    return LocalStorage.instance();
  }

  Future<void> saveData<T>(String key, T value) => _storage.write(key, value);
  T? readData<T>(String key) => _storage.read<T>(key);
  Future<void> removeData(String key) => _storage.remove(key);
  Future<void> clearAll() => _storage.erase();
  bool hasData(String key) => _storage.hasData(key);
}
