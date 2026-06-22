import 'package:dio/dio.dart';

import 'package:pave/data/core/api_client.dart';
import 'package:pave/data/core/http_service.dart';
import 'package:pave/data/core/models/auth_tokens.dart';
import 'package:pave/data/core/models/cached_user.dart';
import 'package:pave/utils/constants/apis.dart';

/// Authentication API repository.
///
/// Public endpoints (login, OAuth, OTP, secret sign-in) go through
/// [HttpService] with `extra: {'skipAuth': true}` so the auth interceptor
/// doesn't attach a Bearer header.
///
/// Authenticated endpoints (logout, getCurrentUser, phone-OTP, device
/// register) go through [ApiClient].
class AuthRepository {
  AuthRepository({
    required HttpService httpService,
    required ApiClient apiClient,
  })  : _httpService = httpService,
        _apiClient = apiClient;

  final HttpService _httpService;
  final ApiClient _apiClient;

  static final _publicOptions = Options(extra: {'skipAuth': true});

  // === OAuth / sign-in ===

  Future<AuthTokens?> signInWithGoogle({
    required String idToken,
    String? nonce,
  }) async {
    final response = await _httpService.post(
      ApiPaths.oauthGoogle,
      data: {
        'id_token': idToken,
        if (nonce != null) 'nonce': nonce,
      },
      options: _publicOptions,
    );
    if (response != null) {
      return AuthTokens.fromJson(response as Map<String, dynamic>);
    }
    return null;
  }

  Future<AuthTokens?> signInWithApple({
    required String identityToken,
    required String authorizationCode,
    required String rawNonce,
    String? fullName,
  }) async {
    final response = await _httpService.post(
      ApiPaths.oauthApple,
      data: {'id_token': identityToken, 'nonce': rawNonce},
      options: _publicOptions,
    );
    if (response != null) {
      return AuthTokens.fromJson(response as Map<String, dynamic>);
    }
    return null;
  }

  /// Dev-only secret sign-in (no OTP). Public endpoint, auth-bypass.
  Future<AuthTokens?> secretSignIn({
    required String email,
    required String phoneNumber,
    String? password,
  }) async {
    final response = await _httpService.post(
      ApiPaths.secretSignIn,
      data: {
        'email': email,
        'phone_number': phoneNumber,
        if (password != null) 'password': password,
      },
      options: _publicOptions,
    );
    if (response != null) {
      return AuthTokens.fromJson(response as Map<String, dynamic>);
    }
    return null;
  }

  // === Email OTP ===

  /// Returns `resend_available_in` cooldown seconds (default 60).
  Future<int> emailSignIn(String email) async {
    final response = await _httpService.post(
      ApiPaths.emailSignIn,
      data: {'email': email},
      options: _publicOptions,
    );
    return _parseResendCooldown(response);
  }

  Future<int> emailResendOtp(String email) async {
    final response = await _httpService.post(
      ApiPaths.emailResendOtp,
      data: {'email': email},
      options: _publicOptions,
    );
    return _parseResendCooldown(response);
  }

  Future<AuthTokens?> emailVerifyOtp(String email, String code) async {
    final response = await _httpService.post(
      ApiPaths.emailVerifyOtp,
      data: {'email': email, 'code': code},
      options: _publicOptions,
    );
    if (response != null) {
      return AuthTokens.fromJson(response as Map<String, dynamic>);
    }
    return null;
  }

  // === Phone OTP (requires auth) ===

  Future<int> phoneAdd(String phoneNumber) async {
    final response = await _apiClient.post(
      ApiPaths.phoneAdd,
      data: {'phone_number': phoneNumber},
    );
    return _parseResendCooldown(response);
  }

  Future<int> phoneResendOtp(String phoneNumber) async {
    final response = await _apiClient.post(
      ApiPaths.phoneResendOtp,
      data: {'phone_number': phoneNumber},
    );
    return _parseResendCooldown(response);
  }

  Future<void> phoneVerifyOtp(String phoneNumber, String code) async {
    await _apiClient.post(
      ApiPaths.phoneVerifyOtp,
      data: {'phone_number': phoneNumber, 'code': code},
    );
  }

  // === User ===

  Future<CachedUser?> getCurrentUser() async {
    final response = await _apiClient.get(ApiPaths.userMe);
    if (response != null) {
      return CachedUser.fromJson(response as Map<String, dynamic>);
    }
    return null;
  }

  // === Devices (FCM) ===

  Future<void> registerDevice({
    required String fcmToken,
    required String deviceId,
    required String deviceType,
    String? deviceName,
  }) async {
    await _apiClient.post(
      ApiPaths.userDevicesRegister,
      data: {
        'fcm_token': fcmToken,
        'device_id': deviceId,
        'platform': deviceType,
        if (deviceName != null) 'device_name': deviceName,
      },
    );
  }

  Future<void> unregisterDevice({required String fcmToken}) async {
    await _apiClient.post(
      ApiPaths.userDevicesUnregister,
      data: {'fcm_token': fcmToken},
    );
  }

  // === Session ===

  Future<bool> logout() async {
    try {
      await _apiClient.post(ApiPaths.logout);
      return true;
    } catch (_) {
      // Even if server logout fails, local logout proceeds.
      return true;
    }
  }

  // === helpers ===

  static int _parseResendCooldown(dynamic response) {
    if (response is Map<String, dynamic>) {
      return (response['resend_available_in'] as num?)?.toInt() ?? 60;
    }
    return 60;
  }
}
