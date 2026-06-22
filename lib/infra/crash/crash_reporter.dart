import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:pave/config/app_config.dart';
import 'package:pave/config/build_config.dart';

/// Sentry crash reporter.
///
/// **§5 fix vs open_eats:**
///   - In the disabled path (DSN missing or feature flag off) we now `await
///     appRunner()` properly (open_eats had a bare `appRunner();` which
///     dropped async errors).
///   - Wired into main.dart from day 1 via `CrashReporter.init(appRunner: ...)`.
///
/// Setup:
///   1. Get DSN from https://sentry.io → Project Settings → Client Keys.
///   2. Add `SENTRY_DSN=...` to `.env.production` (and staging if used).
///   3. Set `FEATURE_CRASH_REPORTING=true` in those env files.
///
/// After release builds, upload debug symbols:
///   sentry-cli upload-dif build/symbols
class CrashReporter {
  CrashReporter._();

  /// Build-time release tag — read by Sentry for stack-trace alignment.
  static String get _release => 'app@${BuildConfig.fullVersion}';

  static double get _tracesSampleRate => AppConfig.isProduction ? 0.2 : 1.0;
  static double get _profilesSampleRate => AppConfig.isProduction ? 0.1 : 1.0;

  static bool get _isEnabled {
    try {
      return AppConfig.featureCrashReporting;
    } catch (_) {
      // AppConfig not initialized yet (tests / very early boot).
      return false;
    }
  }

  /// Initialize Sentry and run the app inside its guarded zone.
  ///
  /// When DSN is missing or the feature flag is off, runs [appRunner]
  /// directly (unguarded, but `ErrorHandler.init` still installs Flutter /
  /// Platform / Isolate listeners).
  static Future<void> init({required Future<void> Function() appRunner}) async {
    final dsn = AppConfig.sentryDsn;

    if (!_isEnabled || dsn == null || dsn.isEmpty) {
      if (kDebugMode) {
        debugPrint(
          'CrashReporter: disabled (featureCrashReporting=${AppConfig.featureCrashReporting}, '
          'dsn=${dsn != null ? "set" : "null"})',
        );
      }
      await appRunner();
      return;
    }

    await SentryFlutter.init(
      (options) {
        options.dsn = dsn;
        options.environment = AppConfig.environment.name;
        options.release = _release;

        // Performance monitoring
        options.tracesSampleRate = _tracesSampleRate;
        // ignore: experimental_member_use
        options.profilesSampleRate = _profilesSampleRate;

        // Session tracking
        options.enableAutoSessionTracking = true;

        // Breadcrumbs (event trail before crash)
        options.enableAutoNativeBreadcrumbs = true;
        options.maxBreadcrumbs = 100;

        // Additional context
        options.attachThreads = true;
        options.attachScreenshot = true;
        // ignore: experimental_member_use
        options.attachViewHierarchy = true;

        // Network
        options.captureFailedRequests = true;
        options.sendDefaultPii = false;

        // Debug only outside production
        options.debug = !AppConfig.isProduction;

        // Hook for filtering / scrubbing
        options.beforeSend = _beforeSend;
      },
      appRunner: appRunner,
    );
  }

  static FutureOr<SentryEvent?> _beforeSend(SentryEvent event, Hint hint) {
    // Examples:
    //   - Drop events: `if (event.throwable is SocketException) return null;`
    //   - Scrub PII: `event = event.copyWith(user: event.user?.copyWith(email: null));`
    return event;
  }

  // === ERROR CAPTURE ===

  static Future<void> captureException(
    dynamic exception, {
    StackTrace? stackTrace,
    String? message,
    Map<String, dynamic>? extras,
  }) async {
    if (!_isEnabled) return;
    await Sentry.captureException(
      exception,
      stackTrace: stackTrace,
      withScope: (scope) {
        if (message != null || extras != null) {
          scope.setContexts('additional_info', {
            if (message != null) 'message': message,
            if (extras != null) ...extras,
          });
        }
      },
    );
  }

  static Future<void> captureMessage(
    String message, {
    SentryLevel level = SentryLevel.info,
    Map<String, dynamic>? extras,
  }) async {
    if (!_isEnabled) return;
    await Sentry.captureMessage(
      message,
      level: level,
      withScope: (scope) {
        if (extras != null) scope.setContexts('additional_info', extras);
      },
    );
  }

  // === USER CONTEXT ===

  static Future<void> setUser({
    String? id,
    String? email,
    String? username,
    Map<String, dynamic>? extras,
  }) async {
    if (!_isEnabled) return;
    await Sentry.configureScope((scope) {
      scope.setUser(
        SentryUser(id: id, email: email, username: username, data: extras),
      );
    });
  }

  static Future<void> clearUser() async {
    if (!_isEnabled) return;
    await Sentry.configureScope((scope) => scope.setUser(null));
  }

  // === BREADCRUMBS / TAGS / CONTEXT ===

  static Future<void> addBreadcrumb({
    required String message,
    String? category,
    Map<String, dynamic>? data,
    SentryLevel level = SentryLevel.info,
  }) async {
    if (!_isEnabled) return;
    await Sentry.addBreadcrumb(
      Breadcrumb(
        message: message,
        category: category,
        data: data,
        level: level,
        timestamp: DateTime.now(),
      ),
    );
  }

  static Future<void> setTag(String key, String value) async {
    if (!_isEnabled) return;
    await Sentry.configureScope((scope) => scope.setTag(key, value));
  }

  static Future<void> setContext(String key, Map<String, dynamic> value) async {
    if (!_isEnabled) return;
    await Sentry.configureScope((scope) => scope.setContexts(key, value));
  }

  // === PERFORMANCE ===

  static ISentrySpan? startTransaction(
    String name,
    String operation, {
    String? description,
  }) {
    if (!_isEnabled) return null;
    return Sentry.startTransaction(
      name,
      operation,
      description: description,
      bindToScope: true,
    );
  }
}
