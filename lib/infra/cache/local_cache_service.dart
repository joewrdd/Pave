import 'package:hive_ce_flutter/hive_flutter.dart';

/// Hive-backed local cache with per-entry TTL support.
///
/// Values are stored as JSON-encodable types (Map, List, String, num, bool).
/// For domain models, serialize via `toJson()` before caching and deserialize
/// with `fromJson()` after retrieval.
///
/// ```dart
/// final cache = Get.find<ILocalCacheService>();
/// await cache.put('feed', 'page_1', resp.toJson(), ttl: Duration(hours: 4));
/// final cached = cache.get<Map>('feed', 'page_1');
/// if (cached != null) {
///   final feed = FeedResponse.fromJson(Map<String, dynamic>.from(cached));
/// }
/// ```
abstract class ILocalCacheService {
  Future<void> init();
  Future<void> openBox(String name);
  Future<void> put<T>(String boxName, String key, T value, {Duration? ttl});
  T? get<T>(String boxName, String key);
  bool isExpired(String boxName, String key);
  bool containsKey(String boxName, String key);
  Future<void> delete(String boxName, String key);
  Future<void> clearBox(String boxName);
  Future<void> clearAll();
  Future<void> evictExpired(String boxName);
  Future<void> close();
}

class LocalCacheService implements ILocalCacheService {
  static const _metaBox = 'cache_meta';
  static const _ttlSuffix = '__ttl';

  bool _initialized = false;

  @override
  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter('app_cache');
    await Hive.openBox<int>(_metaBox);
    _initialized = true;
  }

  @override
  Future<void> openBox(String name) async {
    _assertInitialized();
    if (!Hive.isBoxOpen(name)) {
      try {
        await Hive.openBox<dynamic>(name);
      } catch (_) {
        // Corruption recovery: delete the box and re-create.
        await Hive.deleteBoxFromDisk(name);
        await Hive.openBox<dynamic>(name);
      }
    }
  }

  @override
  Future<void> put<T>(
    String boxName,
    String key,
    T value, {
    Duration? ttl,
  }) async {
    _assertInitialized();
    final box = Hive.box<dynamic>(boxName);
    await box.put(key, value);
    if (ttl != null) {
      final expiresAt = DateTime.now().add(ttl).millisecondsSinceEpoch;
      final meta = Hive.box<int>(_metaBox);
      await meta.put('$boxName:$key$_ttlSuffix', expiresAt);
    }
  }

  @override
  T? get<T>(String boxName, String key) {
    _assertInitialized();
    if (isExpired(boxName, key)) {
      delete(boxName, key);
      return null;
    }
    final value = Hive.box<dynamic>(boxName).get(key);
    if (value == null) return null;
    return value as T;
  }

  @override
  bool isExpired(String boxName, String key) {
    final meta = Hive.box<int>(_metaBox);
    final expiresAt = meta.get('$boxName:$key$_ttlSuffix');
    if (expiresAt == null) return false;
    return DateTime.now().millisecondsSinceEpoch > expiresAt;
  }

  @override
  bool containsKey(String boxName, String key) {
    _assertInitialized();
    if (isExpired(boxName, key)) return false;
    return Hive.box<dynamic>(boxName).containsKey(key);
  }

  @override
  Future<void> delete(String boxName, String key) async {
    _assertInitialized();
    await Hive.box<dynamic>(boxName).delete(key);
    await Hive.box<int>(_metaBox).delete('$boxName:$key$_ttlSuffix');
  }

  @override
  Future<void> clearBox(String boxName) async {
    _assertInitialized();
    final box = Hive.box<dynamic>(boxName);
    await box.clear();
    final meta = Hive.box<int>(_metaBox);
    final keysToRemove = meta.keys
        .where((k) => k.toString().startsWith('$boxName:'))
        .toList();
    await meta.deleteAll(keysToRemove);
    await box.compact();
  }

  @override
  Future<void> clearAll() async {
    _assertInitialized();
    await Hive.deleteFromDisk();
    _initialized = false;
  }

  @override
  Future<void> evictExpired(String boxName) async {
    _assertInitialized();
    final box = Hive.box<dynamic>(boxName);
    final meta = Hive.box<int>(_metaBox);
    final now = DateTime.now().millisecondsSinceEpoch;

    final prefix = '$boxName:';
    final expiredMetaKeys = <dynamic>[];
    final expiredDataKeys = <dynamic>[];

    for (final metaKey in meta.keys) {
      final keyStr = metaKey.toString();
      if (!keyStr.startsWith(prefix) || !keyStr.endsWith(_ttlSuffix)) continue;
      final expiresAt = meta.get(metaKey);
      if (expiresAt != null && now > expiresAt) {
        expiredMetaKeys.add(metaKey);
        final dataKey = keyStr.substring(
          prefix.length,
          keyStr.length - _ttlSuffix.length,
        );
        expiredDataKeys.add(dataKey);
      }
    }

    if (expiredDataKeys.isNotEmpty) {
      await box.deleteAll(expiredDataKeys);
      await meta.deleteAll(expiredMetaKeys);
      await box.compact();
    }
  }

  @override
  Future<void> close() async {
    if (_initialized) {
      await Hive.close();
      _initialized = false;
    }
  }

  void _assertInitialized() {
    assert(_initialized, 'LocalCacheService.init() must be called first.');
  }
}
