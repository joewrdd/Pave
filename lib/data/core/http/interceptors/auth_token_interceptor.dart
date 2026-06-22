import 'package:dio/dio.dart';

import 'package:pave/utils/constants/apis.dart';

import '../../token_manager.dart';

/// Injects the Authorization header at SEND time (not request creation),
/// so the latest token is used even after a token refresh.
///
/// Skipped when:
///   - The request path equals [ApiPaths.refresh] (would loop).
///   - `extra['skipAuth'] == true` (set on public endpoints).
class AuthTokenInterceptor extends Interceptor {
  AuthTokenInterceptor(this._tokenManager);

  final TokenManager _tokenManager;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.path == ApiPaths.refresh) {
      return handler.next(options);
    }
    if (options.extra['skipAuth'] == true) {
      return handler.next(options);
    }

    final token = await _tokenManager.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    return handler.next(options);
  }
}
