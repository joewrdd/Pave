import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:progressive_blur/progressive_blur.dart';

import 'package:pave/app.dart';
import 'package:pave/config/app_config.dart';
import 'package:pave/firebase_options.dart';
import 'package:pave/infra/crash/crash_reporter.dart';
import 'package:pave/infra/logging/logger.dart';
import 'package:pave/utils/error/error_handler.dart';
import 'package:pave/utils/error/error_reporter.dart';
import 'package:pave/utils/local_storage/storage.dart';

// === MODULE IMPORTS START ===
// Module bricks (push, realtime, biometric, ...) inject imports between
// these markers via post_gen hooks. Don't edit them by hand.
// === MODULE IMPORTS END ===

// === MODULE TOP-LEVEL HANDLERS START ===
// FCM background handlers and similar `@pragma('vm:entry-point')` functions
// are injected here by module post_gen hooks. Don't edit them by hand.
// === MODULE TOP-LEVEL HANDLERS END ===

/// Pave entrypoint.
///
/// Boot order is intentional and documented in
/// `~/Desktop/starter_kits/ARCHITECTURE_MAP.md` §2.1.
///
///   1. Logger (so subsequent steps can log).
///   2. AppConfig (Sentry + feature flags need env vars).
///   3. Global Flutter / Platform / Isolate error handlers.
///   4. ErrorReporter (Sentry adapter — no-ops if DSN missing or flag off).
///   5. CrashReporter wraps `runApp` via Sentry's `appRunner` zone.
///   6. Inside the guarded zone: Firebase, Hive (LocalStorage), shaders,
///      splash preserve, runApp.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  LoggerService.configureDefault();

  await AppConfig.init(
    environment: const String.fromEnvironment(
      'ENV',
      defaultValue: 'development',
    ),
  );

  ErrorHandler.init();

  // Sentry adapter wired from day 1. When SENTRY_DSN is empty in .env or
  // FEATURE_CRASH_REPORTING is false, this no-ops gracefully — no manual
  // debug-vs-prod branch in main.
  ErrorReporter.configure(SentryErrorReporter());

  await CrashReporter.init(
    appRunner: () async {
      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } on UnsupportedError catch (e) {
        Log.warning(
          'Firebase not configured — boot continuing without Firebase. '
          'Run `flutterfire configure` to enable. ${e.message}',
          'main',
        );
      } catch (e, stack) {
        Log.error('Firebase init failed unexpectedly', e, stack);
      }

      // === MODULE INIT IN MAIN START ===
      // Module-level init that must run BEFORE InfraBindings (e.g.,
      // FirebaseMessaging.onBackgroundMessage registration) is injected
      // here by module post_gen hooks. Don't edit by hand.
      // === MODULE INIT IN MAIN END ===

      await LocalStorage.init('app_cache');

      await ProgressiveBlurWidget.precache();

      FlutterNativeSplash.preserve(widgetsBinding: WidgetsBinding.instance);

      runApp(const RootApp());
    },
  );
}
