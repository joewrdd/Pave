/// Local (non-sensitive) storage keys for `LocalStorage` (GetStorage).
///
/// Keep all string keys here so producers and consumers can't drift.
class StorageKeys {
  StorageKeys._();

  /// Guest-first onboarding completion flag. Set when onboarding finishes;
  /// read by [UserSessionManager] to decide onboarding vs Home at launch.
  static const String onboardingComplete = 'onboarding_complete';
}
