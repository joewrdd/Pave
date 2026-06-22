import 'package:dio/dio.dart';

import 'package:pave/infra/logging/logger.dart';
import 'package:pave/utils/error/app_exception.dart';

import 'status_code_mapper.dart';

/// Centralized API error handler used by repositories.
///
/// **§5 fix vs open_eats:** removed UI side-effect (open_eats called
/// `Loaders.rateLimitedSnackBar` directly from this data-layer handler).
/// Now [RateLimitedException] is bubbled up unchanged — the UI catches and
/// decides whether to show a snackbar / countdown / inline message.
///
/// Provides:
///   - Consistent logging (`Log.api` before + after, `Log.error` on failure).
///   - DioException → AppException mapping via [StatusCodeMapper].
///   - Catch-all wrapping into [BusinessException] with a tag-derived code.
class ApiErrorHandler {
  const ApiErrorHandler(this.tag);

  final String tag;

  Future<T> handleApiCall<T>({
    required String operation,
    required String method,
    required String endpoint,
    required Future<T> Function() apiCall,
  }) async {
    Log.api(method, endpoint);
    try {
      final result = await apiCall();
      Log.api(method, endpoint, 200);
      return result;
    } on DioException catch (e, stackTrace) {
      final status = e.response?.statusCode;
      Log.api(method, endpoint, status);
      Log.error('$operation failed: ${e.message}', e, stackTrace);
      throw mapDioException(e, operation);
    } catch (e, stackTrace) {
      Log.error('$operation unexpected error: $e', e, stackTrace);
      throw BusinessException(
        'Unexpected error during $operation',
        userMessage: 'Something went wrong. Please try again.',
        code: '${tag.toUpperCase()}_ERR',
        originalException: e,
        stackTrace: stackTrace,
      );
    }
  }

  AppException mapDioException(DioException e, String operation) {
    final status = e.response?.statusCode;
    final responseData = e.response?.data;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutException();
      case DioExceptionType.connectionError:
        return const NoInternetException();
      case DioExceptionType.badResponse:
        return StatusCodeMapper.fromStatusCode(
          status,
          responseData: responseData,
          operation: operation,
          retryAfter: StatusCodeMapper.parseRetryAfter(
            e.response?.headers.value('retry-after'),
          ),
        );
      case DioExceptionType.cancel:
        return NetworkException(
          'Request cancelled',
          userMessage: 'Request was cancelled.',
          code: 'NET_CANCEL',
          originalException: e,
        );
      // ignore: no_default_cases
      default:
        return NetworkException(
          e.message ?? 'Unknown network error',
          code: 'NET_UNKNOWN',
          originalException: e,
        );
    }
  }
}
