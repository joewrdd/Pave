import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'i_storage_service.dart';
import 'models/auth_tokens.dart';
import 'models/cached_user.dart';

/// Single source of truth for authentication tokens.
///
/// All token reads / writes go through this class. Token keys live here
/// and must NOT be duplicated.
///
/// Features:
///   - Token storage / retrieval (delegated to [IStorageService]).
///   - JWT expiration validation with 30-second buffer.
///   - Cached-user storage for offline session restoration.
class TokenManager {
  TokenManager(this._storage);

  final IStorageService _storage;

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _cachedUserKey = 'cached_user';
  static const int _expirationBufferSeconds = 30;

  // === Access ===

  Future<String?> getAccessToken() => _storage.get(_accessTokenKey);
  Future<String?> getRefreshToken() => _storage.get(_refreshTokenKey);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.save(_accessTokenKey, accessToken);
    await _storage.save(_refreshTokenKey, refreshToken);
  }

  Future<void> deleteTokens() async {
    await _storage.remove(_accessTokenKey);
    await _storage.remove(_refreshTokenKey);
  }

  Future<bool> hasTokens() async {
    final accessToken = await getAccessToken();
    final refreshToken = await getRefreshToken();
    if (accessToken == null || refreshToken == null) return false;
    final accessExpired = isTokenExpired(accessToken);
    final refreshExpired = isTokenExpired(refreshToken);
    if (accessExpired && refreshExpired) {
      if (kDebugMode) debugPrint('[TokenManager] Both tokens expired');
      return false;
    }
    return true;
  }

  Future<bool> needsRefresh() async {
    final accessToken = await getAccessToken();
    if (accessToken == null) return true;
    return isTokenExpired(accessToken);
  }

  Future<String?> getValidAccessToken() async {
    final token = await getAccessToken();
    if (token == null) return null;
    if (isTokenExpired(token)) return null;
    return token;
  }

  Future<AuthTokens?> getTokens() async {
    final accessToken = await getAccessToken();
    final refreshToken = await getRefreshToken();
    if (accessToken != null && refreshToken != null) {
      return AuthTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
        tokenType: 'Bearer',
      );
    }
    return null;
  }

  // === Cached user (offline session) ===

  Future<void> saveCachedUser(CachedUser user) async {
    await _storage.save(_cachedUserKey, json.encode(user.toJson()));
  }

  Future<CachedUser?> getCachedUser() async {
    final jsonString = await _storage.get(_cachedUserKey);
    if (jsonString == null) return null;
    try {
      return CachedUser.fromJson(
        json.decode(jsonString) as Map<String, dynamic>,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[TokenManager] Error decoding cached user: $e');
      }
      return null;
    }
  }

  Future<void> deleteCachedUser() => _storage.remove(_cachedUserKey);

  // === JWT validation ===

  /// True when the JWT exp claim is in the past (with 30s buffer).
  /// Returns false for non-JWT tokens — server validates those.
  bool isTokenExpired(String token) {
    try {
      final payload = _decodeJwtPayload(token);
      if (payload == null) return false; // opaque tokens — server decides
      final exp = payload['exp'];
      if (exp == null) {
        if (kDebugMode) {
          debugPrint('[TokenManager] Token has no exp claim — treating as expired');
        }
        return true;
      }
      final expTime =
          DateTime.fromMillisecondsSinceEpoch((exp as int) * 1000);
      final now = DateTime.now();
      final buffered = expTime.subtract(
        const Duration(seconds: _expirationBufferSeconds),
      );
      return now.isAfter(buffered);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[TokenManager] Error checking token expiration: $e');
      }
      return true;
    }
  }

  DateTime? getTokenExpiration(String token) {
    try {
      final payload = _decodeJwtPayload(token);
      if (payload == null) return null;
      final exp = payload['exp'];
      if (exp == null) return null;
      return DateTime.fromMillisecondsSinceEpoch((exp as int) * 1000);
    } catch (_) {
      return null;
    }
  }

  Future<int?> getSecondsUntilExpiry() async {
    final token = await getAccessToken();
    if (token == null) return null;
    final exp = getTokenExpiration(token);
    if (exp == null) return null;
    return exp.difference(DateTime.now()).inSeconds;
  }

  Map<String, dynamic>? _decodeJwtPayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;
      final normalized = _normalizeBase64(parts[1]);
      final decoded = utf8.decode(base64.decode(normalized));
      return json.decode(decoded) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  String _normalizeBase64(String input) {
    var output = input.replaceAll('-', '+').replaceAll('_', '/');
    switch (output.length % 4) {
      case 0:
        break;
      case 2:
        output += '==';
      case 3:
        output += '=';
      default:
        throw const FormatException('Invalid base64 string');
    }
    return output;
  }
}
