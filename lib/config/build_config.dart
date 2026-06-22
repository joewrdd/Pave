// Compile-time configuration injected via `--dart-define`.
//
// Use cases (vs. AppConfig):
//   - Build variant flags that should be const at compile time (tree-shaken).
//   - Values that vary by build target (debug/release/profile).
//   - Anything unsafe to load from a file at runtime.
//
// For runtime configuration loaded from `.env` files, use AppConfig.
class BuildConfig {
  BuildConfig._();

  // ===========================================================================
  // ENVIRONMENT
  // ===========================================================================

  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: 'development',
  );

  static bool get isDevelopment =>
      environment == 'development' || environment == 'dev';

  static bool get isStaging => environment == 'staging' || environment == 'stg';

  static bool get isProduction =>
      environment == 'production' || environment == 'prod';

  // ===========================================================================
  // APP INFO
  // ===========================================================================

  static const String appName = String.fromEnvironment(
    'APP_NAME',
    defaultValue: 'Pave',
  );

  static String get appNameWithSuffix {
    if (isProduction) return appName;
    if (isStaging) return '$appName Beta';
    return '$appName Dev';
  }

  // ===========================================================================
  // BRAND
  // ===========================================================================

  /// Brand profile name. Selects which `lib/config/brands/<brand>.dart` is
  /// active via `_brands` registry in `lib/config/brands/active_brand.dart`.
  static const String brand = String.fromEnvironment(
    'BRAND',
    defaultValue: 'default',
  );

  // ===========================================================================
  // FEATURE TOGGLES (compile-time)
  // ===========================================================================

  static const bool showPerformanceOverlay = bool.fromEnvironment(
    'SHOW_PERFORMANCE_OVERLAY',
    defaultValue: false,
  );

  static const bool showSemanticsDebugger = bool.fromEnvironment(
    'SHOW_SEMANTICS_DEBUGGER',
    defaultValue: false,
  );

  static const bool showRepaintRainbow = bool.fromEnvironment(
    'SHOW_REPAINT_RAINBOW',
    defaultValue: false,
  );

  /// Locks `MediaQuery.textScaler` to 1.0, disabling Dynamic Type scaling.
  ///
  /// Default `false` keeps the app accessible. Set to `true` only if your
  /// design system requires fixed text sizing AND you've documented the
  /// accessibility tradeoff with stakeholders.
  static const bool lockTextScaler = bool.fromEnvironment(
    'LOCK_TEXT_SCALER',
    defaultValue: false,
  );

  // ===========================================================================
  // API CONFIGURATION (compile-time overrides)
  // ===========================================================================

  /// Override the .env API_BASE_URL at build time. Useful for staging builds
  /// pointing at non-default backends. Empty = use .env value.
  static const String? apiHostOverride =
      String.fromEnvironment('API_HOST', defaultValue: '') == ''
          ? null
          : String.fromEnvironment('API_HOST');

  // ===========================================================================
  // BUILD INFO (set by CI)
  // ===========================================================================

  static const String buildNumber = String.fromEnvironment(
    'BUILD_NUMBER',
    defaultValue: '0',
  );

  static const String gitCommit = String.fromEnvironment(
    'GIT_COMMIT',
    defaultValue: 'unknown',
  );

  static const String buildTimestamp = String.fromEnvironment(
    'BUILD_TIMESTAMP',
    defaultValue: '',
  );

  static String get fullVersion {
    final parts = <String>[];
    if (buildNumber != '0') parts.add('Build $buildNumber');
    if (gitCommit != 'unknown') {
      parts.add(gitCommit.substring(0, gitCommit.length.clamp(0, 7)));
    }
    if (parts.isEmpty) return 'Dev Build';
    return parts.join(' • ');
  }
}
