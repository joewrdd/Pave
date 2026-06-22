import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:pave/infra/performance/performance_tracker.dart';
import 'package:pave/ui/auth/screens/getting_started/getting_started.dart';
import 'package:pave/ui/auth/screens/secret_login_screen.dart';
import 'package:pave/ui/auth/screens/splash_router.dart';
import 'package:pave/ui/auth/screens/verify/verify_screen.dart';
import 'package:pave/ui/books/screens/book_details_screen.dart';
import 'package:pave/ui/chat/screens/chat_screen.dart';
import 'package:pave/ui/navigation/nav.dart';
import 'package:pave/ui/onboarding/screens/onboarding_screen.dart';
import 'package:pave/ui/settings/screens/settings_screen.dart';
import 'package:pave/ui/shared/dev/pave_gallery_screen.dart';

import 'routes.dart';

/// Global route registry.
///
/// **§5 cleanup vs open_eats:** the per-route boilerplate (10 lines per
/// page wrapping in `_wrapWithPerformanceTracking`) is now collapsed via
/// [_track] — keeps the routes table scannable at a glance.
class AppRoutes {
  AppRoutes._();

  static List<GetPage<dynamic>> get pages => [
        _track(CustomRoutes.splash, () => const SplashRouterScreen()),
        _track(
          CustomRoutes.gettingStarted,
          () => const GettingStartedScreen(),
        ),
        _track(CustomRoutes.verify, () => const VerifyScreen()),
        _track(CustomRoutes.onboarding, () => const OnboardingScreen()),
        _track(CustomRoutes.navigation, () => const NavigationMenu()),
        _track(CustomRoutes.settings, () => const SettingsScreen()),
        _track(CustomRoutes.chat, () => const ChatScreen()),
        _track(CustomRoutes.bookDetails, () => const BookDetailsScreen()),

        // Dev-only — never registered in release builds.
        if (kDebugMode)
          _track(CustomRoutes.secretLogin, () => const SecretLoginScreen()),
        if (kDebugMode)
          _track(CustomRoutes.gallery, () => const PaveGalleryScreen()),
      ];

  /// Helper that wraps a page builder in [PerformanceTracker] (debug only).
  static GetPage<dynamic> _track(
    String name,
    Widget Function() builder, {
    Bindings? binding,
    Transition? transition,
  }) {
    return GetPage<dynamic>(
      name: name,
      page: () => kDebugMode
          ? PerformanceTracker(screenName: name, child: builder())
          : builder(),
      binding: binding,
      transition: transition,
    );
  }
}
