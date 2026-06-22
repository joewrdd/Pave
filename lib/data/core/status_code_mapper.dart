import 'package:pave/utils/error/app_exception.dart';

/// Single source of truth for HTTP status code → [AppException] mapping.
///
/// Used by both [HttpResponseParser] and [ApiErrorHandler] so status-to-
/// exception mapping is consistent across the entire HTTP stack.
class StatusCodeMapper {
  StatusCodeMapper._();

  /// Maps an HTTP [statusCode] to the appropriate [AppException].
  ///
  /// [responseData] is the raw response body. We extract the server's
  /// `message`, machine-readable `error_code`, and field-level `details`.
  ///
  /// [retryAfter] is the parsed `Retry-After` header (caller-supplied).
  /// Surfaced via [RateLimitedException] for 429s so the UI can render a
  /// countdown.
  ///
  /// [operation] is an optional label included in error messages for
  /// traceability ("fetchMenu", "submitOrder", etc.).
  static AppException fromStatusCode(
    int? statusCode, {
    dynamic responseData,
    String? operation,
    Duration? retryAfter,
  }) {
    final serverMessage = _extractMessage(responseData);
    final fieldErrors = _extractFieldErrors(responseData);
    final errorCode = _extractErrorCode(responseData);

    switch (statusCode) {
      case 400:
        return ValidationException(
          serverMessage ?? 'Bad request',
          fieldErrors: fieldErrors,
          code: 'HTTP_400',
          errorCode: errorCode,
        );
      case 401:
        return UnauthorizedException(
          message: serverMessage ?? 'Authentication required',
          userMessage: serverMessage,
          code: 'HTTP_401',
          errorCode: errorCode,
        );
      case 403:
        return UnauthorizedException(
          message: serverMessage ?? 'Access forbidden',
          userMessage: serverMessage ??
              'You do not have permission to perform this action.',
          code: 'HTTP_403',
          errorCode: errorCode,
        );
      case 404:
        return NotFoundException(
          message: operation != null
              ? 'Resource not found for $operation'
              : 'Resource not found',
          userMessage: serverMessage,
          code: 'HTTP_404',
          errorCode: errorCode,
        );
      case 409:
        return ConflictException(
          message: serverMessage ?? 'Conflict',
          userMessage: serverMessage,
          code: 'HTTP_409',
          errorCode: errorCode,
        );
      case 422:
        return ValidationException(
          serverMessage ?? 'Validation failed',
          fieldErrors: fieldErrors,
          userMessage: serverMessage,
          code: 'HTTP_422',
          errorCode: errorCode,
        );
      case 429:
        return RateLimitedException(
          message: serverMessage ?? 'Too many requests',
          userMessage: serverMessage ??
              'Too many requests. Please try again later.',
          retryAfter: retryAfter,
          code: 'HTTP_429',
          errorCode: errorCode,
        );
      case 500:
      case 502:
      case 503:
      case 504:
        return ServerException(
          message: serverMessage ?? 'Server error',
          statusCode: statusCode,
          code: 'HTTP_$statusCode',
          errorCode: errorCode,
        );
      default:
        return NetworkException(
          serverMessage ?? 'HTTP error $statusCode',
          userMessage: 'An error occurred. Please try again.',
          code: 'HTTP_$statusCode',
          errorCode: errorCode,
        );
    }
  }

  /// Parses an HTTP `Retry-After` header into a [Duration].
  static Duration? parseRetryAfter(String? headerValue) {
    if (headerValue == null) return null;
    final seconds = int.tryParse(headerValue.trim());
    if (seconds == null || seconds <= 0) return null;
    return Duration(seconds: seconds);
  }

  static String? _extractMessage(dynamic responseData) {
    if (responseData is Map<String, dynamic>) {
      return responseData['message']?.toString() ??
          responseData['error']?.toString();
    }
    return null;
  }

  static String? _extractErrorCode(dynamic responseData) {
    if (responseData is Map<String, dynamic>) {
      final code = responseData['error_code'];
      if (code is String && code.isNotEmpty) return code;
    }
    return null;
  }

  static Map<String, String>? _extractFieldErrors(dynamic responseData) {
    if (responseData is! Map<String, dynamic>) return null;

    final details = responseData['details'];
    if (details is List) {
      final result = <String, String>{};
      for (final entry in details) {
        if (entry is Map<String, dynamic>) {
          final field = entry['field'];
          final message = entry['message'];
          if (field is String && field.isNotEmpty && message != null) {
            result[field] = message.toString();
          }
        }
      }
      if (result.isNotEmpty) return result;
    }

    final errors = responseData['errors'];
    if (errors is Map<String, dynamic>) {
      return errors.map((k, v) => MapEntry(k, v.toString()));
    }

    return null;
  }
}
