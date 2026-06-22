import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Runtime configuration loaded from `.env` files via flutter_dotenv.
///
/// Use cases (vs. [BuildConfig]):
///   - Secrets and DSNs that vary per environment.
///   - Feature flags toggled by ops without rebuilding.
///   - API endpoints, OAuth client IDs, third-party keys.
///
/// Initialize in `main.dart` before any code that reads these values.
enum Environment { development, staging, production }

class AppConfig {
  AppConfig._();

  static bool _initialized = false;
  static Environment _environment = Environment.development;

  static Future<void> init({String? environment}) async {
    if (_initialized) return;

    final envString = environment ??
        const String.fromEnvironment('ENV', defaultValue: 'development');

    _environment = _parseEnvironment(envString);

    final envFile = _envFileName(_environment);
    String? loadedFile;

    try {
      await dotenv.load(fileName: envFile);
      loadedFile = envFile;
    } catch (e) {
      // §5 fix: .env.example fallback ONLY in debug builds.
      // Production must have its real env file or fail loud.
      if (kDebugMode) {
        debugPrint(
          '[AppConfig] $envFile not found. Trying .env.example fallback. '
          'To configure: cp .env.example $envFile',
        );
        try {
          await dotenv.load(fileName: '.env.example');
          loadedFile = '.env.example (fallback)';
        } catch (_) {
          debugPrint(
            '[AppConfig] No .env files found. Using built-in defaults.',
          );
        }
      } else {
        rethrow;
      }
    }

    _initialized = true;

    if (kDebugMode && loadedFile != null) {
      debugPrint('══════════════════════════════════════════════════════════');
      debugPrint('APP CONFIGURATION LOADED');
      debugPrint('══════════════════════════════════════════════════════════');
      debugPrint('Config File : $loadedFile');
      debugPrint('Environment : ${_environment.name}');
      debugPrint('API URL     : $apiBaseUrl');
      debugPrint('Debug Mode  : $debugMode');
      debugPrint('══════════════════════════════════════════════════════════');
    }

    _validate();
  }

  // ===========================================================================
  // ENVIRONMENT
  // ===========================================================================

  static Environment get environment => _environment;
  static bool get isDevelopment => _environment == Environment.development;
  static bool get isStaging => _environment == Environment.staging;
  static bool get isProduction => _environment == Environment.production;

  static bool get debugMode =>
      _getBool('DEBUG_MODE', defaultValue: kDebugMode);

  // ===========================================================================
  // API
  // ===========================================================================

  static String get apiBaseUrl =>
      _getString('API_BASE_URL', defaultValue: 'http://localhost:8000');

  static String get apiVersion =>
      _getString('API_VERSION', defaultValue: 'v1');

  static String get apiUrl => '$apiBaseUrl/api/$apiVersion';

  static int get apiTimeout => _getInt('API_TIMEOUT', defaultValue: 30);

  static Duration get apiTimeoutDuration => Duration(seconds: apiTimeout);

  // ===========================================================================
  // AUTH
  // ===========================================================================

  static String get encryptionKey {
    final key = _getStringOrNull('ENCRYPTION_KEY');
    if ((key == null || key.isEmpty) && isProduction) {
      throw StateError(
        'ENCRYPTION_KEY must be set in production. '
        'Add ENCRYPTION_KEY (32+ chars) to .env.production.',
      );
    }
    return key ?? 'default-dev-key-do-not-use-in-production';
  }

  static String? get oauthClientId => _getStringOrNull('OAUTH_CLIENT_ID');
  static String? get oauthClientSecret =>
      _getStringOrNull('OAUTH_CLIENT_SECRET');

  // ===========================================================================
  // THIRD-PARTY
  // ===========================================================================

  static String? get sentryDsn => _getStringOrNull('SENTRY_DSN');
  static String? get analyticsId => _getStringOrNull('ANALYTICS_ID');

  // ===========================================================================
  // FEATURE FLAGS
  // ===========================================================================

  static bool get featureBiometrics =>
      _getBool('FEATURE_BIOMETRICS', defaultValue: true);

  static bool get featurePushNotifications =>
      _getBool('FEATURE_PUSH_NOTIFICATIONS', defaultValue: true);

  static bool get featureAnalytics =>
      _getBool('FEATURE_ANALYTICS', defaultValue: !isDevelopment);

  static bool get featureCrashReporting =>
      _getBool('FEATURE_CRASH_REPORTING', defaultValue: !isDevelopment);

  // ===========================================================================
  // DEV FLAGS
  // ===========================================================================

  static bool get useMockApi => _getBool('USE_MOCK_API', defaultValue: false);

  static bool get bypassAuth {
    if (isProduction) return false; // Hard-coded prod safety.
    return _getBool('BYPASS_AUTH', defaultValue: false);
  }

  static bool get showDebugBanner =>
      _getBool('SHOW_DEBUG_BANNER', defaultValue: isDevelopment);

  // ===========================================================================
  // PRIVATE HELPERS
  // ===========================================================================

  static Environment _parseEnvironment(String env) {
    switch (env.toLowerCase()) {
      case 'prod':
      case 'production':
        return Environment.production;
      case 'staging':
      case 'stg':
        return Environment.staging;
      case 'dev':
      case 'development':
      default:
        return Environment.development;
    }
  }

  static String _envFileName(Environment env) {
    switch (env) {
      case Environment.production:
        return '.env.production';
      case Environment.staging:
        return '.env.staging';
      case Environment.development:
        return '.env.development';
    }
  }

  static String _getString(String key, {required String defaultValue}) {
    final v = dotenv.env[key];
    return (v != null && v.isNotEmpty) ? v : defaultValue;
  }

  static String? _getStringOrNull(String key) {
    final v = dotenv.env[key];
    return (v != null && v.isNotEmpty) ? v : null;
  }

  static int _getInt(String key, {required int defaultValue}) {
    final v = dotenv.env[key];
    if (v == null || v.isEmpty) return defaultValue;
    return int.tryParse(v) ?? defaultValue;
  }

  static bool _getBool(String key, {required bool defaultValue}) {
    final v = dotenv.env[key]?.toLowerCase();
    if (v == null || v.isEmpty) return defaultValue;
    return v == 'true' || v == '1' || v == 'yes';
  }

  static void _validate() {
    final errors = <String>[];

    if (isProduction) {
      final key = encryptionKey;
      if (key.startsWith('default-dev-key') ||
          key.startsWith('YOUR_SECURE') ||
          key.startsWith('dev-only-key') ||
          key.length < 32) {
        errors.add(
          'ENCRYPTION_KEY must be a real production key (min 32 chars)',
        );
      }
      if (apiBaseUrl.contains('localhost')) {
        errors.add('API_BASE_URL should not be localhost in production');
      }
    }

    if (errors.isNotEmpty) {
      final message = 'Configuration errors:\n${errors.join('\n')}';
      if (isProduction) {
        throw Exception(message);
      } else if (kDebugMode) {
        debugPrint('⚠️ $message');
      }
    }
  }
}
