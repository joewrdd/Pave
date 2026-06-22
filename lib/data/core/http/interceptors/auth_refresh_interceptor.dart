import 'dart:async';

import 'package:dio/dio.dart';

import 'package:pave/infra/logging/logger.dart';
import 'package:pave/utils/constants/apis.dart';

import '../../token_manager.dart';

/// Handles 401 responses with automatic token refresh.
///
/// Uses [QueuedInterceptor] so concurrent requests pause while a single
/// refresh executes. Once refreshed, the original failing request is retried
/// with the new token.
///
/// Features:
///   - Single-flight refresh via [Completer].
///   - Resets `retryCount` to 0 so the retried request gets a fresh budget.
///   - Guards against infinite loops via `extra['isRetryAfterRefresh']`.
class AuthRefreshInterceptor extends QueuedInterceptor {
  AuthRefreshInterceptor({
    required TokenManager tokenManager,
    required Future<bool> Function() onTokenRefresh,
    required Future<void> Function() onAuthFailure,
    required Dio dio,
  })  : _tokenManager = tokenManager,
        _onTokenRefresh = onTokenRefresh,
        _onAuthFailure = onAuthFailure,
        _dio = dio;

  final TokenManager _tokenManager;
  final Future<bool> Function() _onTokenRefresh;
  final Future<void> Function() _onAuthFailure;
  final Dio _dio;

  Completer<bool>? _refreshCompleter;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.requestOptions.path == ApiPaths.refresh) {
      return handler.next(err);
    }
    if (err.type == DioExceptionType.cancel) {
      return handler.next(err);
    }
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }
    if (err.requestOptions.extra['skipAuth'] == true) {
      return handler.next(err);
    }

    final isRetry = err.requestOptions.extra['isRetryAfterRefresh'] == true;
    if (isRetry) {
      Log.warning(
        '401 on retry — refresh token likely invalid',
        'AuthRefreshInterceptor',
      );
      await _onAuthFailure();
      return handler.next(err);
    }

    Log.debug('401 received — attempting token refresh',
        'AuthRefreshInterceptor');

    try {
      final refreshed = await _executeRefresh();
      if (refreshed) {
        Log.debug('Token refreshed — retrying original request',
            'AuthRefreshInterceptor');
        err.requestOptions.extra['isRetryAfterRefresh'] = true;
        err.requestOptions.extra['retryCount'] = 0;
        final newToken = await _tokenManager.getAccessToken();
        if (newToken != null) {
          err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
        }
        final retryResponse = await _dio.fetch<dynamic>(err.requestOptions);
        return handler.resolve(retryResponse);
      }
    } on DioException catch (e) {
      Log.warning(
        'Token refresh failed due to network: $e',
        'AuthRefreshInterceptor',
      );
      return handler.next(err);
    } catch (e) {
      Log.warning('Token refresh failed: $e', 'AuthRefreshInterceptor');
    }
    await _onAuthFailure();
    return handler.next(err);
  }

  Future<bool> _executeRefresh() async {
    if (_refreshCompleter != null) {
      Log.debug(
        'Waiting for existing refresh to complete',
        'AuthRefreshInterceptor',
      );
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<bool>();
    try {
      final refreshed = await _onTokenRefresh();
      _refreshCompleter!.complete(refreshed);
      return refreshed;
    } catch (e) {
      _refreshCompleter!.complete(false);
      rethrow;
    } finally {
      _refreshCompleter = null;
    }
  }
}
