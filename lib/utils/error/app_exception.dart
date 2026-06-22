/// Standardized exception hierarchy.
///
/// All thrown errors should subclass [AppException] so consumers can:
///   1. Switch on `runtimeType` (or use `is` checks) to decide UX.
///   2. Read `userMessage` for direct UI display.
///   3. Group by `code` (stable internal classification) in logs / metrics.
///   4. Read `errorCode` (server-supplied semantic code) for programmatic
///      branching on backend-meaningful errors (e.g., `INVALID_CURSOR`).
///
/// Crash reporters (Sentry) MUST NOT capture expected user-facing
/// exceptions; only [ServerException], [NetworkException], and
/// non-AppException errors should be reported. See `error_handler.dart`.
library;

abstract class AppException implements Exception {
  final String message;

  /// Human-readable message safe to display to end users.
  final String userMessage;

  /// Internal classification (e.g. `HTTP_400`, `AUTH_001`, `NET_UNKNOWN`).
  /// Stable across releases; safe to switch on for grouping / logging.
  final String? code;

  /// Server-supplied semantic code (e.g., `INVALID_CURSOR`,
  /// `PICK_ALREADY_EXISTS`, `VALIDATION_ERROR`). Read from `error_code` in
  /// the response body. `null` when the server didn't supply one or the
  /// exception originates client-side.
  final String? errorCode;

  final dynamic originalException;
  final StackTrace? stackTrace;

  const AppException({
    required this.message,
    String? userMessage,
    this.code,
    this.errorCode,
    this.originalException,
    this.stackTrace,
  }) : userMessage = userMessage ?? message;

  @override
  String toString() {
    final buf = StringBuffer('$runtimeType: $message');
    if (code != null) buf.write(' [code=$code]');
    if (errorCode != null) buf.write(' [error_code=$errorCode]');
    return buf.toString();
  }
}

// =========================================================================
// NETWORK
// =========================================================================

class NetworkException extends AppException {
  const NetworkException(
    String message, {
    String? userMessage,
    super.code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          message: message,
          userMessage:
              userMessage ?? 'A network error occurred. Please check your connection.',
        );
}

class NoInternetException extends NetworkException {
  const NoInternetException({
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          'No internet connection',
          userMessage: 'No internet connection. Please check your network settings.',
          code: code ?? 'NET_001',
        );
}

class TimeoutException extends NetworkException {
  const TimeoutException({
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          'Request timeout',
          userMessage: 'The request took too long. Please try again.',
          code: code ?? 'NET_002',
        );
}

class ServerException extends NetworkException {
  final int? statusCode;

  const ServerException({
    String? message,
    String? userMessage,
    this.statusCode,
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          message ?? 'Server error',
          userMessage: userMessage ??
              'Something went wrong on our end. Please try again later.',
          code: code ?? 'NET_003',
        );
}

/// Thrown on HTTP 429. Carries the parsed `Retry-After` header so the UI
/// can show a countdown ("Try again in 23s") instead of a static toast.
class RateLimitedException extends NetworkException {
  /// Server-requested wait. `null` if header was missing or unparseable.
  final Duration? retryAfter;

  const RateLimitedException({
    String? message,
    String? userMessage,
    this.retryAfter,
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          message ?? 'Rate limit exceeded',
          userMessage:
              userMessage ?? 'Too many requests. Please try again later.',
          code: code ?? 'NET_429',
        );
}

// =========================================================================
// AUTH
// =========================================================================

class AuthException extends AppException {
  const AuthException(
    String message, {
    String? userMessage,
    super.code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          message: message,
          userMessage: userMessage ?? 'Authentication failed. Please try again.',
        );
}

class InvalidCredentialsException extends AuthException {
  const InvalidCredentialsException({
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          'Invalid credentials',
          userMessage: 'Invalid email or password. Please try again.',
          code: code ?? 'AUTH_001',
        );
}

class SessionExpiredException extends AuthException {
  const SessionExpiredException({
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          'Session expired',
          userMessage: 'Your session has expired. Please sign in again.',
          code: code ?? 'AUTH_002',
        );
}

class UnauthorizedException extends AuthException {
  const UnauthorizedException({
    String? message,
    String? userMessage,
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          message ?? 'Unauthorized',
          userMessage: userMessage ??
              'You are not authorized to perform this action.',
          code: code ?? 'AUTH_003',
        );
}

class AccountLockedException extends AuthException {
  const AccountLockedException({
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          'Account locked',
          userMessage: 'Your account has been locked. Please contact support.',
          code: code ?? 'AUTH_004',
        );
}

// =========================================================================
// VALIDATION
// =========================================================================

class ValidationException extends AppException {
  /// Field-keyed validation errors, e.g., `{'email': 'Invalid format'}`.
  final Map<String, String>? fieldErrors;

  const ValidationException(
    String message, {
    String? userMessage,
    this.fieldErrors,
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          message: message,
          userMessage: userMessage ?? 'Please check your input and try again.',
          code: code ?? 'VAL_001',
        );
}

// =========================================================================
// STORAGE
// =========================================================================

class StorageException extends AppException {
  const StorageException(
    String message, {
    String? userMessage,
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          message: message,
          userMessage: userMessage ?? 'Unable to save data. Please try again.',
          code: code ?? 'STOR_001',
        );
}

class CacheException extends StorageException {
  const CacheException({
    String? message,
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          message ?? 'Cache miss',
          userMessage: 'Data not available offline.',
          code: code ?? 'STOR_002',
        );
}

// =========================================================================
// BUSINESS
// =========================================================================

class BusinessException extends AppException {
  const BusinessException(
    String message, {
    super.userMessage,
    super.code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(message: message);
}

class NotFoundException extends BusinessException {
  const NotFoundException({
    String? message,
    String? userMessage,
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          message ?? 'Resource not found',
          userMessage: userMessage ?? 'The requested item was not found.',
          code: code ?? 'BIZ_001',
        );
}

class OperationNotAllowedException extends BusinessException {
  const OperationNotAllowedException({
    String? message,
    String? userMessage,
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          message ?? 'Operation not allowed',
          userMessage: userMessage ?? 'This operation is not allowed.',
          code: code ?? 'BIZ_002',
        );
}

class ConflictException extends BusinessException {
  const ConflictException({
    String? message,
    String? userMessage,
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          message ?? 'Conflict',
          userMessage: userMessage ?? 'This action conflicts with existing data.',
          code: code ?? 'BIZ_003',
        );
}

// =========================================================================
// FEATURE
// =========================================================================

class FeatureNotAvailableException extends AppException {
  const FeatureNotAvailableException({
    String? message,
    String? userMessage,
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          message: message ?? 'Feature not available',
          userMessage:
              userMessage ?? 'This feature is not available at the moment.',
          code: code ?? 'FEAT_001',
        );
}

class PlatformNotSupportedException extends AppException {
  const PlatformNotSupportedException({
    String? message,
    String? userMessage,
    String? code,
    super.errorCode,
    super.originalException,
    super.stackTrace,
  }) : super(
          message: message ?? 'Platform not supported',
          userMessage:
              userMessage ?? 'This feature is not available on your device.',
          code: code ?? 'FEAT_002',
        );
}
