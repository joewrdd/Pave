// =============================================================================
// CACHE WARMER — Stub
// =============================================================================
//
// Pre-populates critical caches on app startup to eliminate cold-start latency.
// Call AFTER auth is resolved but BEFORE navigating to the home screen.
//
// ## When to wire up
// When your repositories (FeedRepository, AddressRepository, etc.) are
// connected to real APIs.
//
// ## Where to call
// In `SplashRouterScreen` or after `UserSessionManager._initializeUserSession`:
//   await CacheWarmer.warmCriticalCaches();
//
// ## Implementation plan
//
// class CacheWarmer {
//   CacheWarmer._();
//
//   /// Warms all critical caches in parallel. Fire-and-forget — failures are
//   /// silently swallowed (cache warming is best-effort).
//   static Future<void> warmCriticalCaches() async {
//     await Future.wait([
//       _warmFeed(),
//       _warmAddresses(),
//     ], eagerError: false);
//   }
//
//   static Future<void> _warmFeed() async {
//     try {
//       await Get.find<IFeedRepository>().getFeed();
//     } catch (_) { /* swallow */ }
//   }
//
//   static Future<void> _warmAddresses() async {
//     try {
//       await Get.find<IAddressRepository>().getAddresses();
//     } catch (_) { /* swallow */ }
//   }
// }
//
// ## Cache warming priority
//
// | Data            | Priority | Why                                       |
// |-----------------|----------|-------------------------------------------|
// | First-screen    | Critical | First view after login                    |
// | User addresses  | High     | Needed for delivery / location selectors  |
// | Categories      | Medium   | Likely next navigation                    |
// | Detail views    | Low      | Recently viewed only                      |
