import 'package:dio/dio.dart';

import 'package:pave/config/app_config.dart';
import 'package:pave/infra/logging/logger.dart';
import 'package:pave/utils/constants/apis.dart';

import 'http_service.dart';
import 'models/auth_tokens.dart';
import 'models/standard_response.dart';
import 'token_manager.dart';

/// Authenticated API client.
///
/// Delegates HTTP operations to [HttpService] (which owns the interceptor
/// chain). Owns the token-refresh API call: when `AuthRefreshInterceptor`
/// catches a 401, it calls [refreshToken] on this class.
///
/// `_dioForRefresh` is a SEPARATE Dio instance — never goes through the
/// auth interceptors, avoiding recursive refresh loops.
class ApiClient {
  ApiClient({
    required HttpService httpService,
    required TokenManager tokenManager,
  })  : _httpService = httpService,
        _tokenManager = tokenManager {
    _dioForRefresh = _createRefreshDio();
  }

  final HttpService _httpService;
  final TokenManager _tokenManager;
  late final Dio _dioForRefresh;

  Dio _createRefreshDio() {
    return Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: AppConfig.apiTimeoutDuration,
        receiveTimeout: AppConfig.apiTimeoutDuration,
        responseType: ResponseType.json,
      ),
    );
  }

  /// Refresh tokens. Called by `AuthRefreshInterceptor` on 401.
  ///
  /// Returns true on success (new tokens saved), false on auth failure
  /// (refresh token invalid / expired).
  Future<bool> refreshToken() async {
    try {
      Log.debug('Attempting token refresh', 'ApiClient');
      final refreshToken = await _tokenManager.getRefreshToken();
      if (refreshToken == null) {
        Log.warning('No refresh token available', 'ApiClient');
        return false;
      }

      final response = await _dioForRefresh.post<dynamic>(
        ApiPaths.refresh,
        data: {'refresh_token': refreshToken},
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        Log.warning(
          'Token refresh failed with status: ${response.statusCode}',
          'ApiClient',
        );
        return false;
      }

      AuthTokens tokens;
      try {
        final standard = StandardResponse<Map<String, dynamic>>.fromJson(
          response.data as Map<String, dynamic>,
          (data) => data as Map<String, dynamic>,
        );
        if (!standard.success) {
          Log.warning(
            'Token refresh failed: ${standard.message}',
            'ApiClient',
          );
          return false;
        }
        tokens = AuthTokens.fromJson(standard.data!);
      } catch (_) {
        // Backend doesn't follow StandardResponse — accept flat shape.
        tokens = AuthTokens.fromJson(response.data as Map<String, dynamic>);
      }

      await _tokenManager.saveTokens(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      );
      Log.debug('Token refresh successful', 'ApiClient');
      return true;
    } on DioException catch (e) {
      Log.error('Token refresh failed', e);
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) {
        await _tokenManager.deleteTokens();
        return false;
      }
      rethrow;
    } catch (e) {
      Log.error('Token refresh failed unexpectedly', e);
      rethrow;
    }
  }

  // === HTTP passthrough ===

  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) =>
      _httpService.get(path, queryParameters: queryParameters);

  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool idempotent = false,
  }) =>
      _httpService.post(
        path,
        data: data,
        queryParameters: queryParameters,
        idempotent: idempotent,
      );

  Future<dynamic> put(String path, {dynamic data}) =>
      _httpService.put(path, data: data);

  Future<dynamic> patch(
    String path, {
    dynamic data,
    bool idempotent = false,
  }) =>
      _httpService.patch(path, data: data, idempotent: idempotent);

  Future<dynamic> delete(String path, {dynamic data}) =>
      _httpService.delete(path, data: data);
}
