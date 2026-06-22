import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'package:pave/data/core/api_client.dart';
import 'package:pave/data/core/http_service.dart';
import 'package:pave/data/core/i_storage_service.dart';
import 'package:pave/data/core/secure_storage_services.dart';
import 'package:pave/data/core/token_manager.dart';
import 'package:pave/data/repositories/auth/auth_repo.dart';
import 'package:pave/data/repositories/auth/i_auth_service.dart';
import 'package:pave/data/repositories/auth/local_auth_service.dart';
import 'package:pave/data/shared/session/user_session_manager.dart';
import 'package:pave/infra/cache/local_cache_service.dart';
import 'package:pave/infra/logging/logger.dart';
import 'package:pave/utils/helpers/network_manager.dart';
import 'package:pave/utils/local_storage/storage.dart';

// === MODULE IMPORTS START ===
// Module bricks inject imports between these markers via post_gen hooks.
// Don't edit them by hand.
import 'package:pave/infra/deep_links/deep_link_service.dart';
// === MODULE IMPORTS END ===

import 'domain_bindings.dart';

/// Global infrastructure DI registration.
///
/// **§5 fix vs open_eats:**
///   - Split into `InfraBindings` + `DomainBindings`. Infra is generic and
///     ships in `flutter_core`. Domain is empty by default and is the
///     extension point for app-specific repositories / services.
///   - All swappable services use INTERFACE registration consistently
///     (open_eats had a mix). Easier to swap mocks in tests.
///
/// Order matters: [Get.find] respects registration order.
class InfraBindings extends Bindings {
  @override
  void dependencies() {
    // 1. Logger — registered first so subsequent registrations can log.
    Get.put<ILoggerService>(LoggerService.delegate, permanent: true);

    // 2. Storage (sensitive — tokens, encryption keys).
    Get.put<IStorageService>(SecureStorageService(), permanent: true);

    // 3. Local KV (non-sensitive — assumes LocalStorage.init('app_cache')
    //    was called in main.dart). Hard-fail if not — silent skip is worse
    //    than a startup crash.
    if (!LocalStorage.isInitialized) {
      throw StateError(
        'LocalStorage.init() must be called in main.dart before InfraBindings.',
      );
    }
    Get.put<LocalStorage>(LocalStorage.instance(), permanent: true);

    // 4. Object cache (Hive, persistent disk cache with TTL).
    Get.put<ILocalCacheService>(LocalCacheService(), permanent: true);

    // 5. HTTP service (Dio + interceptor chain — wired below after deps).
    Get.put<HttpService>(HttpService(), permanent: true);

    // 6. Token manager (depends on IStorageService).
    Get.put<TokenManager>(
      TokenManager(Get.find<IStorageService>()),
      permanent: true,
    );

    // 7. API client (depends on HttpService + TokenManager).
    Get.put<ApiClient>(
      ApiClient(
        httpService: Get.find<HttpService>(),
        tokenManager: Get.find<TokenManager>(),
      ),
      permanent: true,
    );

    // 8. Auth repository (depends on HttpService + ApiClient).
    Get.put<AuthRepository>(
      AuthRepository(
        httpService: Get.find<HttpService>(),
        apiClient: Get.find<ApiClient>(),
      ),
      permanent: true,
    );

    // 9. Auth service. Pave is a mock/offline app, so we wire the fully-local
    //    [LocalAuthService] (no backend). To move to a real backend later, swap
    //    this for the network-backed `AuthService` (already implemented):
    //
    //    Get.put<IAuthService>(AuthService(
    //      apiClient: Get.find<ApiClient>(),
    //      tokenManager: Get.find<TokenManager>(),
    //      authRepository: Get.find<AuthRepository>(),
    //    ), permanent: true);
    Get.put<IAuthService>(
      LocalAuthService(Get.find<LocalStorage>()),
      permanent: true,
    );

    // 10. Network monitor (registered before SSE / push so they can subscribe).
    Get.put<NetworkManager>(NetworkManager(), permanent: true);

    // 11. Wire HTTP auth interceptor — late binding because ApiClient.refreshToken
    //     needs ApiClient registered first.
    final httpService = Get.find<HttpService>();
    httpService.configureAuthInterceptor(
      tokenManager: Get.find<TokenManager>(),
      onTokenRefresh: () => Get.find<ApiClient>().refreshToken(),
      onAuthFailure: () => Get.find<TokenManager>().deleteTokens(),
    );

    // 12. Initialize the local cache service (Hive boxes will open lazily).
    unawaited(_initializeCache());

    // 13. User session manager — depends on IAuthService + TokenManager.
    Get.put<UserSessionManager>(UserSessionManager(), permanent: true);

    // 14. Domain bindings (empty by default — fill with your app's services).
    DomainBindings().dependencies();

    // === MODULE BINDINGS START ===
    // Module bricks inject `Get.put(...)` registrations here via post_gen
    // hooks. Don't edit them by hand.
    Get.put<DeepLinkService>(
      DeepLinkService(),
      permanent: true,
    );

    // === MODULE BINDINGS END ===
  }

  Future<void> _initializeCache() async {
    try {
      await Get.find<ILocalCacheService>().init();
    } catch (e) {
      // Cache init failure shouldn't block app startup — log and continue.
      if (kDebugMode) debugPrint('[InfraBindings] Cache init failed: $e');
    }
  }
}

/// Tiny local helper to fire-and-forget a Future without `await` while still
/// silencing the unawaited_futures lint.
void unawaited(Future<void> future) {}
