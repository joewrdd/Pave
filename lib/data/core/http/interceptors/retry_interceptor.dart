import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';

import 'package:pave/infra/logging/logger.dart';

import '../retry_config.dart';

/// Retries transient failures with exponential backoff + jitter.
///
/// Features:
///   - Respects `Retry-After` header on 429 responses.
///   - Respects idempotency: POST/PATCH require explicit
///     `extra['idempotent'] = true` to be retried.
///   - Detects non-repeatable bodies (FormData with files, streams) and
///     skips retry unless caller provides `extra['dataBuilder'] = () => freshBody`.
///   - Total deadline cap prevents unbounded retry on slow networks.
///   - Skips 401 (handled by [AuthRefreshInterceptor]) and cancellations.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({required RetryConfig config, required Dio dio})
      : _config = config,
        _dio = dio;

  final RetryConfig _config;
  final Dio _dio;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) return handler.next(err);
    if (err.type == DioExceptionType.cancel) return handler.next(err);
    if (err.requestOptions.cancelToken?.isCancelled == true) {
      return handler.next(err);
    }
    if (!_isRetryable(err)) return handler.next(err);
    if (!_canRetryBody(err.requestOptions)) {
      Log.warning(
        'Skipping retry: non-repeatable body without dataBuilder',
        'RetryInterceptor',
      );
      return handler.next(err);
    }

    final retryCount = err.requestOptions.extra['retryCount'] as int? ?? 0;
    if (retryCount >= _config.maxRetries) {
      Log.warning(
        'Max retries (${_config.maxRetries}) exceeded',
        'RetryInterceptor',
      );
      return handler.next(err);
    }

    final now = DateTime.now();
    final startTime =
        err.requestOptions.extra['retryStartTime'] as DateTime? ?? now;
    if (retryCount == 0) {
      err.requestOptions.extra['retryStartTime'] = startTime;
    }

    final elapsed = now.difference(startTime);
    if (elapsed >= _config.totalDeadline) {
      Log.warning(
        'Total deadline (${_config.totalDeadline.inSeconds}s) exceeded after ${elapsed.inSeconds}s',
        'RetryInterceptor',
      );
      return handler.next(err);
    }

    var delay = _config.retryOptions.delay(retryCount);

    if (err.response?.statusCode == 429) {
      final retryAfterDelay = _parseRetryAfter(err.response);
      if (retryAfterDelay != null) {
        delay = retryAfterDelay;
        Log.debug(
          'Using Retry-After header: ${delay.inSeconds}s',
          'RetryInterceptor',
        );
      }
    }

    final remaining = _config.totalDeadline - elapsed;
    if (delay > remaining) {
      Log.debug(
        'Delay ${delay.inMilliseconds}ms exceeds remaining deadline ${remaining.inMilliseconds}ms — skipping retry',
        'RetryInterceptor',
      );
      return handler.next(err);
    }

    Log.debug(
      'Retryable error (${err.response?.statusCode ?? err.type}). '
      'Attempt ${retryCount + 1}/${_config.maxRetries}. '
      'Retrying in ${delay.inMilliseconds}ms...',
      'RetryInterceptor',
    );

    await Future<void>.delayed(delay);

    if (err.requestOptions.cancelToken?.isCancelled == true) {
      return handler.next(err);
    }

    _rebuildBodyIfNeeded(err.requestOptions);
    err.requestOptions.extra['retryCount'] = retryCount + 1;

    try {
      final response = await _dio.fetch<dynamic>(err.requestOptions);
      return handler.resolve(response);
    } on DioException catch (retryError) {
      return handler.next(retryError);
    }
  }

  bool _isRetryable(DioException error) {
    final method = error.requestOptions.method.toUpperCase();
    final isIdempotent = _config.retryableMethods.contains(method) ||
        error.requestOptions.extra['idempotent'] == true;
    if (!isIdempotent) return false;

    final isRetryableStatus = error.response?.statusCode != null &&
        _config.retryableStatusCodes.contains(error.response!.statusCode);
    final isRetryableException =
        _config.retryableExceptionTypes.contains(error.type);
    return isRetryableStatus || isRetryableException;
  }

  bool _canRetryBody(RequestOptions options) {
    final data = options.data;
    if (data == null) return true;
    if (options.extra['dataBuilder'] != null) return true;
    if (data is FormData && data.files.isNotEmpty) return false;
    if (data is Stream) return false;
    return true;
  }

  void _rebuildBodyIfNeeded(RequestOptions options) {
    final builder = options.extra['dataBuilder'];
    if (builder is Function) {
      try {
        options.data = builder();
        Log.debug('Rebuilt request body via dataBuilder', 'RetryInterceptor');
      } catch (e) {
        Log.warning('dataBuilder threw: $e', 'RetryInterceptor');
      }
    }
  }

  Duration? _parseRetryAfter(Response<dynamic>? response) {
    final value = response?.headers.value('retry-after');
    if (value == null) return null;
    final seconds = int.tryParse(value);
    if (seconds == null || seconds <= 0) return null;
    final capped = min(seconds, _config.retryOptions.maxDelay.inSeconds);
    return Duration(seconds: capped);
  }
}
