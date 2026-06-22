import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:oktoast/oktoast.dart';

import 'package:pave/bin/infra_bindings.dart';
import 'package:pave/config/build_config.dart';
import 'package:pave/routes/app_routes.dart';
import 'package:pave/routes/routes.dart';
import 'package:pave/utils/theme/responsive/responsive_tier.dart';
import 'package:pave/utils/theme/theme.dart';
// === MODULE APP IMPORTS START ===
// Module-level imports for app.dart (e.g., AppLocalizations) are injected
// here by module post_gen hooks. Don't edit by hand.
// === MODULE APP IMPORTS END ===

/// Per-(brightness, tier) [ThemeData] cache.
///
/// Building the full ThemeData on every [MaterialApp.builder] rebuild is
/// expensive (12+ ThemeExtensions, full Material component theme rebuild).
/// We memoize per (Brightness, ResponsiveTier) tuple and look up O(1) per
/// rebuild.
class _ThemeCache {
  static final Map<(Brightness, ResponsiveTier), ThemeData> _cache = {};

  static ThemeData get(Brightness brightness, ResponsiveTier tier) {
    return _cache.putIfAbsent((
      brightness,
      tier,
    ), () => AppThemeBuilder.buildTheme(brightness, tier));
  }
}

class RootApp extends StatelessWidget {
  const RootApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: OKToast(
        child: GetMaterialApp(
          title: BuildConfig.appNameWithSuffix,
          debugShowCheckedModeBanner: false,
          showPerformanceOverlay: BuildConfig.showPerformanceOverlay,
          showSemanticsDebugger: BuildConfig.showSemanticsDebugger,
          checkerboardOffscreenLayers: BuildConfig.showRepaintRainbow,
          // ClickHouse is a dark-only experience in v1. Force dark regardless
          // of the device setting; the light theme is parked (still built).
          themeMode: ThemeMode.dark,
          theme: AppThemeBuilder.darkTheme,
          darkTheme: AppThemeBuilder.darkTheme,
          initialBinding: InfraBindings(),
          getPages: AppRoutes.pages,
          initialRoute: CustomRoutes.splash,
          // === MODULE APP CONFIG START ===
          // Module-level GetMaterialApp config (e.g., localizationsDelegates,
          // supportedLocales) is injected here by module post_gen hooks.
          // Don't edit by hand.
          // === MODULE APP CONFIG END ===
          builder: (context, child) {
            final width = MediaQuery.of(context).size.width;
            final tier = ResponsiveTier.fromWidth(width);
            final brightness = Theme.of(context).brightness;
            final responsiveTheme = _ThemeCache.get(brightness, tier);

            // Dynamic Type honored by default. Pass --dart-define=LOCK_TEXT_SCALER=true
            // at build time if your design system requires fixed text sizing
            // (note: this is an accessibility tradeoff — locking text means
            // users who set system font size larger get no scaling).
            final originalScaler = MediaQuery.of(context).textScaler;
            final scaler =
                BuildConfig.lockTextScaler
                    ? originalScaler.clamp(
                      minScaleFactor: 1.0,
                      maxScaleFactor: 1.0,
                    )
                    : originalScaler;

            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: scaler),
              child: Theme(data: responsiveTheme, child: child!),
            );
          },
        ),
      ),
    );
  }
}
