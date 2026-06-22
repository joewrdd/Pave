import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'package:pave/data/core/models/auth_tokens.dart';
import 'package:pave/data/core/models/cached_user.dart';
import 'package:pave/data/core/token_manager.dart';
import 'package:pave/data/repositories/auth/i_auth_service.dart';
import 'package:pave/infra/logging/logger.dart';
import 'package:pave/routes/routes.dart';
import 'package:pave/utils/constants/storage_keys.dart';
import 'package:pave/utils/error/app_exception.dart';
import 'package:pave/utils/local_storage/storage.dart';

/// Navigation intent stored by [UserSessionManager] for `SplashRouterScreen`
/// to consume after the splash animation completes.
sealed class PendingNavigation {
  const PendingNavigation();
}

class NavNamed extends PendingNavigation {
  const NavNamed(this.route, {this.arguments});
  final String route;
  final dynamic arguments;
}

class NavWidget extends PendingNavigation {
  const NavWidget(this.builder, {this.binding});
  final Widget Function() builder;
  final Bindings? binding;
}

/// Central authentication state controller.
///
/// Reactive properties drive splash routing, navigation guards, and
/// per-controller `isLoggedIn` checks. Owns:
///   - Login flows (Google / Apple / email-OTP / phone-OTP / secret).
///   - Session bootstrap on app launch (`_checkInitialLoginState`).
///   - Offline session restoration via cached user.
///   - User-scoped DI lifecycle ([UserBindings] hook).
///   - Logout cleanup.
class UserSessionManager extends GetxController {
  UserSessionManager()
      : _authService = Get.find<IAuthService>(),
        _tokenManager = Get.find<TokenManager>();

  final IAuthService _authService;
  final TokenManager _tokenManager;

  final Rx<CachedUser?> _currentUser = Rx<CachedUser?>(null);
  final RxBool _isLoading = false.obs;
  final RxBool _isCheckingAuth = false.obs;
  final RxBool _isGoogleLoading = false.obs;
  final RxBool _isAppleLoading = false.obs;
  final RxBool _isLoggedIn = false.obs;
  final RxBool isOfflineSession = false.obs;

  final Rx<PendingNavigation?> pendingNavigation = Rx<PendingNavigation?>(null);

  CachedUser? get currentUser => _currentUser.value;
  bool get isLoading => _isLoading.value;
  bool get isCheckingAuth => _isCheckingAuth.value;
  bool get isGoogleLoading => _isGoogleLoading.value;
  bool get isAppleLoading => _isAppleLoading.value;
  bool get isLoggedIn => _isLoggedIn.value;
  RxBool get isLoggedInStream => _isLoggedIn;

  /// Tags of user-scoped controllers that should be deleted on logout.
  /// Add via your feature bindings; cleared automatically by
  /// [_clearUserSpecificControllers].
  static const List<String> _userSpecificControllers = <String>[];

  @override
  void onInit() {
    super.onInit();
    _checkInitialLoginState();
  }

  @override
  void onClose() {
    _currentUser.close();
    _isLoading.close();
    _isCheckingAuth.close();
    _isGoogleLoading.close();
    _isAppleLoading.close();
    _isLoggedIn.close();
    isOfflineSession.close();
    pendingNavigation.close();
    super.onClose();
  }

  /// Guest-first entry: routing is decided by the LOCAL onboarding-complete
  /// flag, never by auth. Pave has no user backend, so login is optional — a
  /// returning guest goes straight to Home. We still best-effort restore an
  /// existing auth session (to greet the user by name) but never block on it.
  Future<void> _checkInitialLoginState() async {
    _isCheckingAuth(true);
    Log.info('Checking initial entry state (guest-first)', 'UserSessionManager');
    try {
      // Best-effort silent session restore — failures fall back to guest.
      try {
        final loggedIn = await _authService.checkIsLoggedIn();
        if (loggedIn) await _initializeUserSession();
      } catch (e) {
        Log.warning('Silent session restore skipped (guest): $e',
            'UserSessionManager');
      }

      final onboardingDone =
          LocalStorage.instance().readData<bool>(StorageKeys.onboardingComplete) ??
              false;

      // Entry order: signed-in or already-onboarded → straight to the app;
      // a brand-new guest sees the Welcome (sign-in) screen FIRST, where they
      // can sign in or choose "continue as guest" (→ onboarding).
      final goToApp = _isLoggedIn.value || onboardingDone;
      pendingNavigation.value = goToApp
          ? const NavNamed(CustomRoutes.navigation)
          : const NavNamed(CustomRoutes.gettingStarted);
      Log.info(
        goToApp ? 'Returning → /navigation' : 'First run → /getting-started',
        'UserSessionManager',
      );
    } catch (e) {
      Log.error('Entry check failed — defaulting to onboarding', e);
      pendingNavigation.value = const NavNamed(CustomRoutes.onboarding);
    } finally {
      _isCheckingAuth(false);
    }
  }

  // === Login flows ===

  Future<AuthTokens?> loginWithGoogle() async {
    _isGoogleLoading(true);
    try {
      final tokens = await _authService.signInWithGoogle();
      if (tokens != null) await _initializeUserSession();
      return tokens;
    } catch (e) {
      Log.error('Google sign-in error', e);
      rethrow;
    } finally {
      _isGoogleLoading(false);
    }
  }

  Future<AuthTokens?> loginWithApple() async {
    _isAppleLoading(true);
    try {
      final tokens = await _authService.signInWithApple();
      if (tokens != null) await _initializeUserSession();
      return tokens;
    } catch (e) {
      Log.error('Apple sign-in error', e);
      rethrow;
    } finally {
      _isAppleLoading(false);
    }
  }

  Future<void> secretLogin({
    required String email,
    required String phoneNumber,
    String? password,
  }) async {
    _isLoading(true);
    try {
      final tokens = await _authService.secretSignIn(
        email: email,
        phoneNumber: phoneNumber,
        password: password,
      );
      if (tokens != null) await _initializeUserSession();
    } finally {
      _isLoading(false);
    }
  }

  Future<void> initializeAfterAuth() => _initializeUserSession();

  // === Logout ===

  Future<void> logout() async {
    _isLoading(true);
    Log.info('Logout for ${currentUser?.id ?? "unknown"}', 'UserSessionManager');
    try {
      await _authService.logout();
    } catch (_) {
      // Server logout failure shouldn't block local logout.
    } finally {
      await _destroyUserSession();
      _isLoading(false);
    }
  }

  // === Session lifecycle ===

  Future<void> _initializeUserSession() async {
    Log.info('Initializing user session', 'UserSessionManager');
    try {
      final user = await _authService.getCurrentUser();
      _currentUser(user);
      _isLoggedIn(true);
      isOfflineSession(false);
      // A successful sign-in means the user is past the Welcome/onboarding gate.
      await LocalStorage.instance()
          .saveData(StorageKeys.onboardingComplete, true);
      if (user != null) {
        await _tokenManager.saveCachedUser(user);
      }
      _registerUserBindings();
    } on NetworkException catch (e) {
      Log.warning('Network error during session init — preserving tokens: $e');
      rethrow;
    } catch (e) {
      Log.error('Failed to initialize user session', e);
      await _destroyUserSession();
      rethrow;
    }
  }

  Future<void> _destroyUserSession() async {
    _currentUser(null);
    _isLoggedIn(false);
    isOfflineSession(false);
    _clearUserSpecificControllers();
    await _authService.clearTokens();
    await _tokenManager.deleteCachedUser();
  }

  void _clearUserSpecificControllers() {
    for (final tag in _userSpecificControllers) {
      if (Get.isRegistered<dynamic>(tag: tag)) {
        Get.delete<dynamic>(tag: tag, force: true);
      }
    }
  }

  void _registerUserBindings() {
    if (_isLoggedIn.value) UserBindings().dependencies();
  }

  Future<void> refreshUserData() async {
    if (!_isLoggedIn.value) return;
    try {
      final user = await _authService.getCurrentUser();
      _currentUser(user);
      isOfflineSession(false);
      if (user != null) await _tokenManager.saveCachedUser(user);
    } catch (_) {
      await logout();
    }
  }

  String get userDisplayName => currentUser?.name ?? 'Guest';
}

/// User-scoped dependency bindings.
///
/// Add controllers / services that should only exist while a user is
/// authenticated. Register here AND add their tags to
/// [UserSessionManager._userSpecificControllers] so they're cleared on logout.
class UserBindings extends Bindings {
  @override
  void dependencies() {
    // Example:
    // Get.lazyPut(() => MyUserScopedController(), tag: 'MyUserScopedController');
  }
}
