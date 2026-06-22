import 'dart:io';

import 'package:dio/dio.dart';

import 'package:pave/config/app_config.dart';
import 'package:pave/config/build_config.dart';
import 'package:pave/infra/logging/logger.dart';
import 'package:pave/utils/error/app_exception.dart';

import 'http/http_response_parser.dart';
import 'http/interceptors/auth_refresh_interceptor.dart';
import 'http/interceptors/auth_token_interceptor.dart';
import 'http/interceptors/cache_interceptor_factory.dart';
import 'http/interceptors/deduplication_interceptor.dart';
import 'http/interceptors/retry_interceptor.dart';
import 'http/retry_config.dart';
import 'token_manager.dart';

export 'http/retry_config.dart';

/// Authenticated HTTP service with the full interceptor chain.
///
/// **§5 fix vs open_eats:** the HTTP cache interceptor is now WIRED into
/// the chain by [configureAuthInterceptor] (open_eats defined the factory
/// but never added it to the chain).
///
/// Final chain:
///   1. DeduplicationInterceptor — coalesces identical in-flight GETs.
///   2. AuthTokenInterceptor — injects Bearer at send time.
///   3. CacheInterceptor — Hive-backed disk cache (ETag-aware).
///   4. AuthRefreshInterceptor — single-flight 401 → refresh → retry.
///   5. RetryInterceptor — exponential backoff for transient failures.
class HttpService {
  HttpService({this.retryConfig = const RetryConfig()}) {
    _dio = _createDio();
  }

  late final Dio _dio;
  final HttpResponseParser _parser = const HttpResponseParser();
  final RetryConfig retryConfig;
  bool _authConfigured = false;

  Dio _createDio() {
    String baseUrl;
    Duration timeout;
    try {
      baseUrl = BuildConfig.apiHostOverride ?? AppConfig.apiBaseUrl;
      timeout = AppConfig.apiTimeoutDuration;
    } catch (_) {
      // AppConfig not initialized (tests).
      baseUrl = 'http://localhost:8000';
      timeout = const Duration(seconds: 30);
    }
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: timeout,
        receiveTimeout: timeout,
        responseType: ResponseType.json,
      ),
    );
  }

  /// Configures the full interceptor chain. Call exactly once after
  /// `TokenManager` and `ApiClient` are registered (`InfraBindings` does
  /// this for you).
  ///
  /// [onTokenRefresh] should call `ApiClient.refreshToken()`. Wiring is in
  /// `lib/bin/infra_bindings.dart`.
  Future<void> configureAuthInterceptor({
    required TokenManager tokenManager,
    required Future<bool> Function() onTokenRefresh,
    required Future<void> Function() onAuthFailure,
  }) async {
    if (_authConfigured) {
      Log.warning(
        'configureAuthInterceptor called multiple times — ignoring',
        'HttpService',
      );
      return;
    }
    _authConfigured = true;

    // 1. Deduplication (must be first — keys built before auth header).
    _dio.interceptors.add(DeduplicationInterceptor());

    // 2. Auth token injection.
    _dio.interceptors.add(AuthTokenInterceptor(tokenManager));

    // 3. HTTP response cache (Hive-backed). Initialize lazily on first call
    //    so we don't block startup if cache dir isn't ready yet.
    try {
      await CacheInterceptorFactory.init();
      _dio.interceptors.add(CacheInterceptorFactory.create());
    } catch (e) {
      Log.warning(
        'CacheInterceptor init failed — continuing without HTTP cache: $e',
        'HttpService',
      );
    }

    // 4. Auth refresh (single-flight 401 handling).
    _dio.interceptors.add(
      AuthRefreshInterceptor(
        tokenManager: tokenManager,
        onTokenRefresh: onTokenRefresh,
        onAuthFailure: onAuthFailure,
        dio: _dio,
      ),
    );

    // 5. Retry (must be last).
    _dio.interceptors.add(RetryInterceptor(config: retryConfig, dio: _dio));
  }

  /// Inserts an additional interceptor at [index]. If [index] is omitted,
  /// the interceptor is appended (runs LAST in the chain — after retry).
  ///
  /// Used by opt-in modules (e.g., dev-overlay's network logger) to plug
  /// extra observers into the request pipeline.
  void addInterceptor(Interceptor interceptor, {int? index}) {
    if (index != null) {
      _dio.interceptors.insert(index, interceptor);
    } else {
      _dio.interceptors.add(interceptor);
    }
  }

  // === HTTP methods ===

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return _parser.processResponse(response);
    } on SocketException catch (e) {
      throw NoInternetException(originalException: e);
    } on DioException catch (e) {
      throw _parser.mapDioError(e);
    }
  }

  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    bool idempotent = false,
  }) async {
    try {
      final merged = _mergeIdempotentFlag(options, idempotent);
      final response = await _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: merged,
      );
      return _parser.processResponse(response);
    } on SocketException catch (e) {
      throw NoInternetException(originalException: e);
    } on DioException catch (e) {
      throw _parser.mapDioError(e);
    }
  }

  Future<dynamic> put(String path, {dynamic data, Options? options}) async {
    try {
      final response = await _dio.put<dynamic>(
        path,
        data: data,
        options: options,
      );
      return _parser.processResponse(response);
    } on SocketException catch (e) {
      throw NoInternetException(originalException: e);
    } on DioException catch (e) {
      throw _parser.mapDioError(e);
    }
  }

  Future<dynamic> patch(
    String path, {
    dynamic data,
    Options? options,
    bool idempotent = false,
  }) async {
    try {
      final merged = _mergeIdempotentFlag(options, idempotent);
      final response = await _dio.patch<dynamic>(
        path,
        data: data,
        options: merged,
      );
      return _parser.processResponse(response);
    } on SocketException catch (e) {
      throw NoInternetException(originalException: e);
    } on DioException catch (e) {
      throw _parser.mapDioError(e);
    }
  }

  Future<dynamic> delete(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    try {
      final response = await _dio.delete<dynamic>(
        path,
        data: data,
        options: options,
      );
      return _parser.processResponse(response);
    } on SocketException catch (e) {
      throw NoInternetException(originalException: e);
    } on DioException catch (e) {
      throw _parser.mapDioError(e);
    }
  }

  Options _mergeIdempotentFlag(Options? options, bool idempotent) {
    if (!idempotent) return options ?? Options();
    final extra = Map<String, dynamic>.from(options?.extra ?? {});
    extra['idempotent'] = true;
    if (options == null) return Options(extra: extra);
    return options.copyWith(extra: extra);
  }
}
