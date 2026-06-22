import 'dart:isolate';

import 'package:flutter/foundation.dart';

import 'package:pave/infra/crash/crash_reporter.dart';
import 'package:pave/infra/logging/logger.dart';

import 'app_exception.dart';

/// Severity tier reported to crash analytics.
enum ErrorSeverity { low, medium, high, fatal }

/// Global error handler. Installs Flutter / Platform / Isolate / Zone
/// listeners and forwards to the configured crash reporter.
///
/// Boot order (from main.dart):
///   1. `LoggerService.configureDefault()`
///   2. `AppConfig.init()`
///   3. `ErrorHandler.init()`            ← installs handlers
///   4. `ErrorReporter.configure(...)`   ← chooses adapter
///   5. `CrashReporter.init(appRunner: () => runApp(...))`
class ErrorHandler {
  ErrorHandler._();

  static bool _initialized = false;

  static void init() {
    if (_initialized) return;
    _initialized = true;

    // 1. Flutter framework errors.
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      _handleFlutterError(details);
    };

    // 2. Errors thrown outside the framework (async / platform channels).
    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      _handlePlatformError(error, stack);
      return true;
    };

    // 3. Isolate errors (background isolates spawned by the app).
    Isolate.current.addErrorListener(
      RawReceivePort((dynamic pair) {
        final errorAndStack = pair as List<dynamic>;
        _handleIsolateError(
          errorAndStack.first,
          errorAndStack.last as StackTrace?,
        );
      }).sendPort,
    );

    Log.info('Error handler initialized', 'ErrorHandler');
  }

  /// Manually record an error (use for caught exceptions you want to track).
  static void recordError(
    dynamic error,
    StackTrace? stackTrace, {
    String? reason,
    ErrorSeverity severity = ErrorSeverity.medium,
    Map<String, dynamic>? context,
    bool fatal = false,
  }) {
    final info = _ErrorInfo(
      error: error,
      stackTrace: stackTrace ?? StackTrace.current,
      reason: reason,
      severity: severity,
      context: context,
      source: 'manual',
    );
    _processError(info, fatal: fatal);
  }

  static void recordFlutterError(FlutterErrorDetails details) {
    _handleFlutterError(details);
  }

  // === handlers ===

  static void _handleFlutterError(FlutterErrorDetails details) {
    final info = _ErrorInfo(
      error: details.exception,
      stackTrace: details.stack ?? StackTrace.current,
      reason: details.context?.toString(),
      severity: _categorize(details.exception),
      context: {'library': details.library, 'silent': details.silent},
      source: 'flutter',
    );
    _processError(info, fatal: false);
  }

  static void _handlePlatformError(Object error, StackTrace stack) {
    _processError(
      _ErrorInfo(
        error: error,
        stackTrace: stack,
        severity: ErrorSeverity.high,
        source: 'platform',
      ),
      fatal: true,
    );
  }

  static void _handleIsolateError(dynamic error, StackTrace? stack) {
    _processError(
      _ErrorInfo(
        error: error,
        stackTrace: stack ?? StackTrace.current,
        severity: ErrorSeverity.high,
        source: 'isolate',
      ),
      fatal: true,
    );
  }

  // === processing ===

  static void _processError(_ErrorInfo info, {bool fatal = false}) {
    _logError(info);
    if (!kDebugMode) {
      _reportToCrashReporting(info, fatal: fatal);
    }
  }

  static void _logError(_ErrorInfo info) {
    final message = '''
[${info.source.toUpperCase()}] ${info.severity.name.toUpperCase()} Error
${info.reason != null ? 'Reason: ${info.reason}' : ''}
Error: ${info.error}
${info.context != null ? 'Context: ${info.context}' : ''}
''';
    Log.error(message, info.error, info.stackTrace);

    if (kDebugMode) {
      debugPrint('═══════════════════════════════════════════════════════════');
      debugPrint('ERROR CAPTURED');
      debugPrint('═══════════════════════════════════════════════════════════');
      debugPrint('Source: ${info.source}');
      debugPrint('Severity: ${info.severity.name}');
      debugPrint('Error: ${info.error}');
      if (info.reason != null) debugPrint('Reason: ${info.reason}');
      if (info.context != null) debugPrint('Context: ${info.context}');
      debugPrint('───────────────────────────────────────────────────────────');
      debugPrint('Stack Trace:');
      debugPrint(info.stackTrace.toString());
      debugPrint('═══════════════════════════════════════════════════════════');
    }
  }

  static void _reportToCrashReporting(
    _ErrorInfo info, {
    bool fatal = false,
  }) {
    final error = info.error;

    // Don't report expected/user-facing AppExceptions to Sentry.
    // Only report ServerException + NetworkException (backend / infra
    // problems) and any non-AppException (real bugs).
    if (error is AppException &&
        error is! ServerException &&
        error is! NetworkException) {
      return;
    }

    CrashReporter.captureException(
      error,
      stackTrace: info.stackTrace,
      message: info.reason,
      extras: {
        'source': info.source,
        'severity': info.severity.name,
        'fatal': fatal,
        if (info.context != null)
          ...info.context!.map(
            (k, v) => MapEntry(k, v?.toString() ?? 'null'),
          ),
      },
    );
  }

  static ErrorSeverity _categorize(dynamic error) {
    if (error is TypeError || error is NoSuchMethodError) {
      return ErrorSeverity.high;
    }
    if (error is FormatException || error is ArgumentError) {
      return ErrorSeverity.medium;
    }
    if (error is StateError || error is UnsupportedError) {
      return ErrorSeverity.high;
    }
    return ErrorSeverity.medium;
  }
}

class _ErrorInfo {
  final dynamic error;
  final StackTrace stackTrace;
  final String? reason;
  final ErrorSeverity severity;
  final Map<String, dynamic>? context;
  final String source;

  const _ErrorInfo({
    required this.error,
    required this.stackTrace,
    this.reason,
    required this.severity,
    this.context,
    required this.source,
  });
}
