import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:http_cache_hive_store/http_cache_hive_store.dart';
import 'package:path_provider/path_provider.dart';

/// Factory for the Dio HTTP response cache interceptor.
///
/// **§5 fix vs open_eats:** This factory is now WIRED into the Dio chain by
/// [HttpService.configureAuthInterceptor]. open_eats had it defined but
/// never added to the interceptor list — every request hit the network.
///
/// Storage: Hive-backed, persists across app restarts. Honors ETag /
/// If-None-Match and Cache-Control headers automatically.
class CacheInterceptorFactory {
  CacheInterceptorFactory._();

  static late CacheStore _store;
  static late CacheOptions _defaultOptions;
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    final cacheDir = await _getCacheDir();
    _store = HiveCacheStore(cacheDir, hiveBoxName: 'app_http_cache');
    _defaultOptions = CacheOptions(
      store: _store,
      // Network-first: hit cache if fresh, validate stale via ETag,
      // fall back to network.
      policy: CachePolicy.request,
      // Serve stale cache on server errors (5xx).
      hitCacheOnErrorCodes: const [500, 502, 503, 504],
      // Serve stale cache when offline.
      hitCacheOnNetworkFailure: true,
      // Max staleness — caps how old a cached response can be before we
      // require a fresh network response.
      maxStale: const Duration(days: 1),
      priority: CachePriority.normal,
      allowPostMethod: false,
    );
    _initialized = true;
  }

  /// Creates the [DioCacheInterceptor] to add to the Dio chain.
  /// Add AFTER auth interceptor, BEFORE refresh / retry.
  static DioCacheInterceptor create() {
    _assertInitialized();
    return DioCacheInterceptor(options: _defaultOptions);
  }

  // === Per-request overrides ===

  /// Bypass cache entirely. Use for auth / payments / sensitive data.
  static CacheOptions noCacheOptions() {
    _assertInitialized();
    return _defaultOptions.copyWith(policy: CachePolicy.noCache);
  }

  /// Force network fetch and update cache. Use for pull-to-refresh.
  static CacheOptions refreshOptions() {
    _assertInitialized();
    return _defaultOptions.copyWith(policy: CachePolicy.refreshForceCache);
  }

  /// Override `maxStale` per request.
  static CacheOptions withMaxStale(Duration maxStale) {
    _assertInitialized();
    return _defaultOptions.copyWith(maxStale: maxStale);
  }

  /// Force cache-only response. Use for offline-known-stable data.
  static CacheOptions forceCacheOptions() {
    _assertInitialized();
    return _defaultOptions.copyWith(policy: CachePolicy.forceCache);
  }

  // === Cache management ===

  static Future<void> clearAll() async {
    if (!_initialized) return;
    await _store.clean();
  }

  static Future<void> clearStale() async {
    if (!_initialized) return;
    await _store.clean(staleOnly: true);
  }

  static Future<void> clearByPriority(CachePriority priority) async {
    if (!_initialized) return;
    await _store.clean(priorityOrBelow: priority);
  }

  static Future<void> invalidatePath(RegExp pattern) async {
    if (!_initialized) return;
    await _store.deleteFromPath(pattern);
  }

  static Future<void> dispose() async {
    if (!_initialized) return;
    await _store.close();
    _initialized = false;
  }

  // === Internal ===

  static Future<String> _getCacheDir() async {
    try {
      final dir = await getApplicationCacheDirectory();
      return dir.path;
    } catch (_) {
      final dir = await getTemporaryDirectory();
      return dir.path;
    }
  }

  static void _assertInitialized() {
    assert(
      _initialized,
      'CacheInterceptorFactory.init() must be called first.',
    );
  }
}
