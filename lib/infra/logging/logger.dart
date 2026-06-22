import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

import 'i_logger_service.dart';

export 'i_logger_service.dart';

/// Short alias for call-site convenience: `Log.debug(...)`, `Log.info(...)`, etc.
typedef Log = LoggerService;

/// Singleton delegate forwarding to a configurable [ILoggerService].
///
/// ```dart
/// // In main.dart (before anything that logs):
/// LoggerService.configureDefault();
///
/// // In tests:
/// LoggerService.configure(MockLoggerService());
/// ```
class LoggerService {
  LoggerService._();

  static late ILoggerService _delegate;

  static ILoggerService get delegate => _delegate;

  static void configure(ILoggerService implementation) {
    _delegate = implementation;
  }

  static void configureDefault() => configure(AppLoggerService());

  static void debug(String message, [String? tag]) =>
      _delegate.debug(message, tag);
  static void info(String message, [String? tag]) =>
      _delegate.info(message, tag);
  static void warning(String message, [String? tag]) =>
      _delegate.warning(message, tag);
  static void error(
    String message, [
    dynamic error,
    StackTrace? stackTrace,
  ]) =>
      _delegate.error(message, error, stackTrace);
  static void api(String method, String endpoint, [int? statusCode]) =>
      _delegate.api(method, endpoint, statusCode);
  static void action(String action, [Map<String, dynamic>? params]) =>
      _delegate.action(action, params);
}

/// Production / development default. Wraps `package:logger`.
class AppLoggerService implements ILoggerService {
  final Logger _logger = Logger(
    level: kDebugMode ? Level.debug : Level.warning,
    printer: kDebugMode
        ? PrettyPrinter(methodCount: 2, errorMethodCount: 5)
        : SimplePrinter(),
  );

  @override
  void debug(String message, [String? tag]) {
    if (kDebugMode) _logger.d(tag != null ? '[$tag] $message' : message);
  }

  @override
  void info(String message, [String? tag]) {
    _logger.i(tag != null ? '[$tag] $message' : message);
  }

  @override
  void warning(String message, [String? tag]) {
    _logger.w(tag != null ? '[$tag] $message' : message);
  }

  @override
  void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message,
        error: error, stackTrace: stackTrace ?? StackTrace.current);
  }

  @override
  void api(String method, String endpoint, [int? statusCode]) {
    final status = statusCode != null ? ' → $statusCode' : '';
    _logger.i('[API] $method $endpoint$status');
  }

  @override
  void action(String action, [Map<String, dynamic>? params]) {
    if (kDebugMode) {
      final extra = params != null ? ' $params' : '';
      _logger.d('[ACTION] $action$extra');
    }
  }
}
