import 'package:dio/dio.dart';
import 'package:retry/retry.dart';

/// Configuration for [RetryInterceptor]'s exponential-backoff retry policy.
class RetryConfig {
  const RetryConfig({
    this.retryOptions = const RetryOptions(
      maxAttempts: 4,
      delayFactor: Duration(seconds: 1),
      maxDelay: Duration(seconds: 30),
      randomizationFactor: 0.25,
    ),
    this.totalDeadline = const Duration(seconds: 60),
    this.retryableStatusCodes = const {429, 500, 502, 503, 504},
    this.retryableExceptionTypes = const {
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.connectionError,
    },
    this.retryableMethods = const {'GET', 'PUT', 'DELETE', 'HEAD', 'OPTIONS'},
  });

  final RetryOptions retryOptions;

  /// Hard cap on total time spent across all retry attempts. Prevents
  /// unbounded retries on slow networks.
  final Duration totalDeadline;

  final Set<int> retryableStatusCodes;
  final Set<DioExceptionType> retryableExceptionTypes;

  /// Methods retried by default. Non-idempotent methods (POST/PATCH) require
  /// explicit `extra['idempotent'] = true` to be retried.
  final Set<String> retryableMethods;

  int get maxRetries => retryOptions.maxAttempts - 1;
}
