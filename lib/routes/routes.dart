/// Named route constants.
///
/// Add new routes here AND register the corresponding `GetPage` in
/// `app_routes.dart`. Keeping a single source of truth for the names
/// prevents string-typo bugs at call sites.
class CustomRoutes {
  CustomRoutes._();

  // === Core (always shipped) ===
  static const String splash = '/splash';
  static const String gettingStarted = '/getting-started';
  static const String verify = '/verify';
  static const String onboarding = '/onboarding';
  static const String navigation = '/navigation';
  static const String settings = '/settings';

  // === Dev-only ===
  static const String secretLogin = '/secret-login';
  static const String gallery = '/gallery'; // Phase 0 primitive gallery

  // === Pave product routes ===
  static const String chat = '/chat';
  static const String bookDetails = '/book-details';
}
