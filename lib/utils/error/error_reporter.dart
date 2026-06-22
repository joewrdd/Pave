import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Pluggable error-reporting surface.
///
/// **§5 cleanup vs open_eats:** Sentry adapter is a real implementation now
/// (open_eats had it commented out as a TODO). Wired from day 1 in
/// `main.dart`. When SENTRY_DSN is empty or feature flag is off, calls
/// no-op gracefully — `CrashReporter.init` skips `SentryFlutter.init` and
/// every `Sentry.X` call below either no-ops natively or is short-circuited.
abstract class IErrorReporter {
  Future<void> init();
  Future<void> setUserId(String? userId);
  Future<void> setCustomKey(String key, dynamic value);
  Future<void> log(String message);
  Future<void> recordError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  });
  Future<void> recordFlutterError(FlutterErrorDetails details);
  bool get isEnabled;
  Future<void> setEnabled(bool enabled);
}

/// Singleton facade delegating to the configured implementation.
class ErrorReporter implements IErrorReporter {
  ErrorReporter._();

  static ErrorReporter? _instance;
  static ErrorReporter get instance => _instance ??= ErrorReporter._();

  late final IErrorReporter _delegate;

  /// Wire in a specific implementation.
  static void configure(IErrorReporter implementation) {
    _instance = ErrorReporter._();
    _instance!._delegate = implementation;
  }

  /// Convenience: wire the debug stub for environments without crash reporting.
  static void configureDebug() => configure(DebugErrorReporter());

  @override
  Future<void> init() => _delegate.init();
  @override
  Future<void> setUserId(String? userId) => _delegate.setUserId(userId);
  @override
  Future<void> setCustomKey(String key, dynamic value) =>
      _delegate.setCustomKey(key, value);
  @override
  Future<void> log(String message) => _delegate.log(message);
  @override
  Future<void> recordError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  }) =>
      _delegate.recordError(
        exception,
        stackTrace,
        reason: reason,
        fatal: fatal,
      );
  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) =>
      _delegate.recordFlutterError(details);
  @override
  bool get isEnabled => _delegate.isEnabled;
  @override
  Future<void> setEnabled(bool enabled) => _delegate.setEnabled(enabled);
}

// =========================================================================
// SENTRY ADAPTER (REAL — not stubbed)
// =========================================================================

/// Sentry-backed [IErrorReporter].
///
/// Idempotent: every method no-ops gracefully when Sentry hasn't been
/// initialized (e.g., DSN missing, feature flag off, tests).
class SentryErrorReporter implements IErrorReporter {
  bool _enabled = true;

  bool get _sentryReady => Sentry.isEnabled;

  @override
  Future<void> init() async {
    // Sentry is initialized separately by `CrashReporter.init` which wraps
    // `runApp` in `SentryFlutter.init(appRunner: ...)`. Nothing to do here.
  }

  @override
  Future<void> setUserId(String? userId) async {
    if (!_sentryReady || !_enabled) return;
    await Sentry.configureScope((scope) {
      scope.setUser(userId != null ? SentryUser(id: userId) : null);
    });
  }

  @override
  Future<void> setCustomKey(String key, dynamic value) async {
    if (!_sentryReady || !_enabled) return;
    await Sentry.configureScope((scope) {
      scope.setTag(key, value.toString());
    });
  }

  @override
  Future<void> log(String message) async {
    if (!_sentryReady || !_enabled) return;
    await Sentry.addBreadcrumb(Breadcrumb(message: message));
  }

  @override
  Future<void> recordError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    if (!_sentryReady || !_enabled) return;
    await Sentry.captureException(
      exception,
      stackTrace: stackTrace,
      hint: reason != null ? Hint.withMap({'reason': reason}) : null,
    );
  }

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {
    if (!_sentryReady || !_enabled) return;
    await Sentry.captureException(
      details.exception,
      stackTrace: details.stack,
    );
  }

  @override
  bool get isEnabled => _enabled && _sentryReady;

  @override
  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
  }
}

// =========================================================================
// DEBUG ADAPTER
// =========================================================================

class DebugErrorReporter implements IErrorReporter {
  bool _enabled = true;

  @override
  Future<void> init() async {
    if (kDebugMode) debugPrint('[ErrorReporter] Debug reporter initialized');
  }

  @override
  Future<void> setUserId(String? userId) async {
    if (kDebugMode) debugPrint('[ErrorReporter] User ID set: $userId');
  }

  @override
  Future<void> setCustomKey(String key, dynamic value) async {
    if (kDebugMode) debugPrint('[ErrorReporter] Custom key: $key = $value');
  }

  @override
  Future<void> log(String message) async {
    if (kDebugMode) debugPrint('[ErrorReporter] Log: $message');
  }

  @override
  Future<void> recordError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    if (kDebugMode) {
      debugPrint('[ErrorReporter] ${fatal ? 'FATAL ' : ''}Error: $exception');
      if (reason != null) debugPrint('[ErrorReporter] Reason: $reason');
      if (stackTrace != null) {
        debugPrint('[ErrorReporter] Stack:\n$stackTrace');
      }
    }
  }

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {
    if (kDebugMode) {
      debugPrint('[ErrorReporter] Flutter error: ${details.exception}');
    }
  }

  @override
  bool get isEnabled => _enabled;

  @override
  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
  }
}
