import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'package:pave/data/core/api_client.dart';
import 'package:pave/data/core/models/auth_tokens.dart';
import 'package:pave/data/core/models/cached_user.dart';
import 'package:pave/data/core/token_manager.dart';
import 'package:pave/infra/logging/logger.dart';

import 'auth_repo.dart';
import 'i_auth_service.dart';

/// Concrete [IAuthService] orchestrating [AuthRepository], [TokenManager],
/// and platform OAuth SDKs.
///
/// **§5 fix vs open_eats:** uses the *interface* registration in
/// `InfraBindings` so tests can swap a mock without touching production code.
class AuthService implements IAuthService {
  AuthService({
    required ApiClient apiClient,
    required TokenManager tokenManager,
    required AuthRepository authRepository,
  })  : _apiClient = apiClient,
        _tokenManager = tokenManager,
        _authRepository = authRepository;

  // ignore: unused_field
  final ApiClient _apiClient;
  final TokenManager _tokenManager;
  final AuthRepository _authRepository;

  // === Google ===

  @override
  Future<AuthTokens?> signInWithGoogle() async {
    try {
      final googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize();
      final account = await googleSignIn.authenticate();
      final auth = account.authentication;
      final idToken = auth.idToken;
      if (idToken == null) {
        Log.warning('Google sign-in: no ID token returned');
        return null;
      }
      final tokens = await _authRepository.signInWithGoogle(idToken: idToken);
      if (tokens != null) {
        await saveTokens(
          accessToken: tokens.accessToken,
          refreshToken: tokens.refreshToken,
        );
      }
      return tokens;
    } catch (e, stack) {
      Log.error('Google sign-in failed', e, stack);
      rethrow;
    }
  }

  // === Apple ===

  @override
  Future<AuthTokens?> signInWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final identityToken = credential.identityToken;
      final authorizationCode = credential.authorizationCode;
      if (identityToken == null) {
        Log.warning('Apple sign-in: no identity token returned');
        return null;
      }
      final tokens = await _authRepository.signInWithApple(
        identityToken: identityToken,
        authorizationCode: authorizationCode,
        rawNonce: '',
        fullName: [credential.givenName, credential.familyName]
            .whereType<String>()
            .join(' ')
            .trim(),
      );
      if (tokens != null) {
        await saveTokens(
          accessToken: tokens.accessToken,
          refreshToken: tokens.refreshToken,
        );
      }
      return tokens;
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return null;
      }
      rethrow;
    } catch (e, stack) {
      Log.error('Apple sign-in failed', e, stack);
      rethrow;
    }
  }

  @override
  Future<AuthTokens?> secretSignIn({
    required String email,
    required String phoneNumber,
    String? password,
  }) async {
    final tokens = await _authRepository.secretSignIn(
      email: email,
      phoneNumber: phoneNumber,
      password: password,
    );
    if (tokens != null) {
      await saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
    }
    return tokens;
  }

  // === Email OTP ===

  @override
  Future<int> emailSignIn(String email) =>
      _authRepository.emailSignIn(email);

  @override
  Future<int> emailResendOtp(String email) =>
      _authRepository.emailResendOtp(email);

  @override
  Future<AuthTokens?> emailVerifyOtp(String email, String code) async {
    final tokens = await _authRepository.emailVerifyOtp(email, code);
    if (tokens != null) {
      await saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
    }
    return tokens;
  }

  // === Phone OTP ===

  @override
  Future<int> phoneAdd(String phoneNumber) =>
      _authRepository.phoneAdd(phoneNumber);

  @override
  Future<int> phoneResendOtp(String phoneNumber) =>
      _authRepository.phoneResendOtp(phoneNumber);

  @override
  Future<void> phoneVerifyOtp(String phoneNumber, String code) =>
      _authRepository.phoneVerifyOtp(phoneNumber, code);

  // === Email/password (legacy / direct) ===

  @override
  Future<bool> login(String email, String password) async {
    Log.warning(
      'Direct email/password login not implemented in starter — '
      'use email OTP instead. Returning false.',
    );
    return false;
  }

  // === Token / session ===

  @override
  bool get isLoggedIn {
    // Sync check — call checkIsLoggedIn() for the source-of-truth async one.
    return false;
  }

  @override
  Future<bool> checkIsLoggedIn() => _tokenManager.hasTokens();

  @override
  Future<AuthTokens?> getTokens() => _tokenManager.getTokens();

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) =>
      _tokenManager.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );

  @override
  Future<void> clearTokens() => _tokenManager.deleteTokens();

  @override
  Future<bool> refreshToken() => _apiClient.refreshToken();

  @override
  Future<CachedUser?> getCurrentUser() => _authRepository.getCurrentUser();

  @override
  Future<void> logout() async {
    try {
      await _authRepository.logout();
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    } finally {
      await clearTokens();
      await _tokenManager.deleteCachedUser();
      if (kDebugMode) debugPrint('[AuthService] Logged out + tokens cleared');
    }
  }
}
