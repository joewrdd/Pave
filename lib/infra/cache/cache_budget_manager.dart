import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

/// Cache priority tiers — lower tiers evicted first.
enum CacheTier {
  /// Prefetched / speculative data. Evict first.
  expendable,

  /// Search suggestions, promotional banners.
  low,

  /// Feed data, recently viewed content.
  medium,

  /// User profile, saved addresses, favorites.
  high,

  /// Active order data, payment state. Never auto-evict.
  critical,
}

/// Manages total disk-cache budget across all caching layers.
///
/// Default 200 MB total budget split:
///   Images           100 MB  (cached_network_image)
///   HTTP responses    25 MB  (dio_cache_interceptor)
///   Local cache       50 MB  (Hive — LocalCacheService)
///   Headroom          25 MB  (reserved for growth)
///
/// Call [enforce] on app resume / cold start / after large writes. The
/// check is cheap when under threshold so calling frequently is safe.
class CacheBudgetManager {
  CacheBudgetManager._();

  static int maxBudgetBytes = 200 * 1024 * 1024;

  /// Threshold (0.0–1.0) at which eviction starts.
  static double evictionThreshold = 0.7;

  /// Threshold (0.0–1.0) at which aggressive eviction kicks in.
  static double aggressiveThreshold = 0.9;

  /// Checks total cache size and evicts if over [evictionThreshold].
  ///
  /// Safe to call frequently — returns immediately if under threshold.
  static Future<void> enforce() async {
    final cacheDir = await _getCacheDirectory();
    if (cacheDir == null) return;

    final currentBytes = await getDirectorySize(cacheDir);
    final ratio = currentBytes / maxBudgetBytes;

    if (ratio < evictionThreshold) return;

    if (ratio >= aggressiveThreshold) {
      await _aggressiveEviction(cacheDir);
    } else {
      await _normalEviction(cacheDir);
    }
  }

  /// Call from `WidgetsBindingObserver.didHaveMemoryPressure`.
  /// Clears Flutter's image cache (zero-cost — images reload from disk).
  static void onMemoryPressure() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }

  static Future<int> currentUsageBytes() async {
    final cacheDir = await _getCacheDirectory();
    if (cacheDir == null) return 0;
    return getDirectorySize(cacheDir);
  }

  static Future<double> currentUsageRatio() async {
    final bytes = await currentUsageBytes();
    return bytes / maxBudgetBytes;
  }

  static Future<int> getDirectorySize(Directory dir) async {
    var totalSize = 0;
    if (!await dir.exists()) return 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        try {
          totalSize += await entity.length();
        } on FileSystemException {
          // File deleted between listing and stat — skip.
        }
      }
    }
    return totalSize;
  }

  // === internal ===

  static Future<void> _normalEviction(Directory cacheDir) async {
    await _deleteSubdirectory(cacheDir, 'search_cache');
    await _deleteSubdirectory(cacheDir, 'dio_http_cache');
  }

  static Future<void> _aggressiveEviction(Directory cacheDir) async {
    await _normalEviction(cacheDir);
    await _deleteSubdirectory(cacheDir, 'feed_cache');
    await _deleteSubdirectory(cacheDir, 'libCachedImageData');
  }

  static Future<Directory?> _getCacheDirectory() async {
    try {
      return await getApplicationCacheDirectory();
    } catch (_) {
      return getTemporaryDirectory();
    }
  }

  static Future<void> _deleteSubdirectory(
    Directory parent,
    String name,
  ) async {
    final dir = Directory('${parent.path}/$name');
    if (await dir.exists()) {
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Already deleted or locked — skip.
      }
    }
  }
}
