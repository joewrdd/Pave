import 'dart:async';
import 'dart:collection';

class _Entry<V> {
  _Entry({
    required this.value,
    required this.expiresAt,
    required this.createdAt,
  });
  final V value;
  final DateTime? expiresAt;
  final DateTime createdAt;
  bool get isExpired =>
      expiresAt != null && DateTime.now().isAfter(expiresAt!);
}

/// Immutable snapshot of cache performance metrics.
class CacheStatistics {
  const CacheStatistics({
    required this.hits,
    required this.misses,
    required this.evictions,
    required this.expirations,
    required this.currentSize,
    required this.maxSize,
  });
  final int hits;
  final int misses;
  final int evictions;
  final int expirations;
  final int currentSize;
  final int maxSize;

  double get hitRate {
    final total = hits + misses;
    return total == 0 ? 0 : hits / total;
  }

  double get missRate {
    final total = hits + misses;
    return total == 0 ? 0 : misses / total;
  }

  @override
  String toString() =>
      'CacheStatistics(hits: $hits, misses: $misses, evictions: $evictions, '
      'expirations: $expirations, size: $currentSize/$maxSize, '
      'hitRate: ${(hitRate * 100).toStringAsFixed(1)}%)';
}

enum EvictionReason { capacity, expired, explicit, replaced }

typedef EvictionListener<K, V> = void Function(
  K key,
  V value,
  EvictionReason reason,
);

/// Generic, type-safe in-memory LRU cache with per-entry TTL, eviction
/// callbacks, and performance statistics.
///
/// Single-flight `getOrPut` coalesces concurrent async loads of the same key.
class MemoryCache<K, V> {
  MemoryCache({int maxSize = 100, this.defaultTtl, this.onEvict})
      : assert(maxSize >= 1, 'maxSize must be >= 1'),
        _maxSize = maxSize;

  final int _maxSize;
  final Duration? defaultTtl;
  final EvictionListener<K, V>? onEvict;

  final LinkedHashMap<K, _Entry<V>> _map = LinkedHashMap<K, _Entry<V>>();
  final Map<K, Completer<V>> _inFlight = {};

  int _hits = 0;
  int _misses = 0;
  int _evictions = 0;
  int _expirations = 0;

  int get maxSize => _maxSize;
  int get length => _map.length;
  bool get isEmpty => _map.isEmpty;
  bool get isNotEmpty => _map.isNotEmpty;
  Iterable<K> get keys => _map.keys;

  V? get(K key) {
    final entry = _map[key];
    if (entry == null) {
      _misses++;
      return null;
    }
    if (entry.isExpired) {
      _remove(key, EvictionReason.expired);
      _expirations++;
      _misses++;
      return null;
    }
    _map.remove(key);
    _map[key] = entry;
    _hits++;
    return entry.value;
  }

  bool containsKey(K key) {
    final entry = _map[key];
    if (entry == null) return false;
    if (entry.isExpired) {
      _remove(key, EvictionReason.expired);
      _expirations++;
      return false;
    }
    return true;
  }

  V? peek(K key) {
    final entry = _map[key];
    if (entry == null) return null;
    if (entry.isExpired) {
      _remove(key, EvictionReason.expired);
      _expirations++;
      return null;
    }
    return entry.value;
  }

  void put(K key, V value, {Duration? ttl}) {
    final effectiveTtl = ttl ?? defaultTtl;
    final now = DateTime.now();
    final existing = _map.remove(key);
    if (existing != null) {
      _notify(key, existing.value, EvictionReason.replaced);
    }
    _map[key] = _Entry<V>(
      value: value,
      expiresAt: effectiveTtl != null && effectiveTtl > Duration.zero
          ? now.add(effectiveTtl)
          : null,
      createdAt: now,
    );
    _enforceMaxSize();
  }

  /// Returns cached value if present + fresh, otherwise calls [ifAbsent].
  /// Concurrent callers for the same [key] await the same [Future].
  Future<V> getOrPut(
    K key, {
    required FutureOr<V> Function() ifAbsent,
    Duration? ttl,
  }) async {
    final entry = _map[key];
    if (entry != null && !entry.isExpired) {
      _map.remove(key);
      _map[key] = entry;
      _hits++;
      return entry.value;
    }
    if (entry != null) {
      _remove(key, EvictionReason.expired);
      _expirations++;
    }
    _misses++;

    if (_inFlight.containsKey(key)) return _inFlight[key]!.future;

    final completer = Completer<V>();
    _inFlight[key] = completer;
    completer.future.ignore();

    try {
      final value = await ifAbsent();
      put(key, value, ttl: ttl);
      completer.complete(value);
      return value;
    } catch (e, st) {
      completer.completeError(e, st);
      rethrow;
    } finally {
      _inFlight.remove(key);
    }
  }

  V? remove(K key) {
    final entry = _map[key];
    if (entry == null) return null;
    _remove(key, EvictionReason.explicit);
    return entry.value;
  }

  void clear() {
    if (onEvict != null) {
      for (final entry in _map.entries) {
        _notify(entry.key, entry.value.value, EvictionReason.explicit);
      }
    }
    _map.clear();
  }

  /// Removes all entries whose key matches [test]. Returns the count.
  int invalidateWhere(bool Function(K key) test) {
    final keys = _map.keys.where(test).toList();
    for (final k in keys) {
      _remove(k, EvictionReason.explicit);
    }
    return keys.length;
  }

  /// Removes all expired entries. Returns the count pruned.
  int prune() {
    final now = DateTime.now();
    final expired = _map.entries
        .where((e) =>
            e.value.expiresAt != null && now.isAfter(e.value.expiresAt!))
        .map((e) => e.key)
        .toList();
    for (final k in expired) {
      _remove(k, EvictionReason.expired);
      _expirations++;
    }
    return expired.length;
  }

  CacheStatistics get statistics => CacheStatistics(
        hits: _hits,
        misses: _misses,
        evictions: _evictions,
        expirations: _expirations,
        currentSize: _map.length,
        maxSize: _maxSize,
      );

  void resetStatistics() {
    _hits = 0;
    _misses = 0;
    _evictions = 0;
    _expirations = 0;
  }

  // === internal ===

  void _remove(K key, EvictionReason reason) {
    final entry = _map.remove(key);
    if (entry != null) _notify(key, entry.value, reason);
  }

  void _enforceMaxSize() {
    while (_map.length > _maxSize) {
      final eldest = _map.keys.first;
      _remove(eldest, EvictionReason.capacity);
      _evictions++;
    }
  }

  void _notify(K key, V value, EvictionReason reason) {
    if (onEvict != null) {
      try {
        onEvict!(key, value, reason);
      } catch (_) {
        // Never let a listener crash the cache.
      }
    }
  }
}
