import 'package:flutter/material.dart';

/// Immutable brand profile.
///
/// Each brand defines its own profile in `lib/config/brands/<brand>.dart`.
/// The active profile is selected at build time via the `BRAND` dart-define
/// and resolved through `active_brand.dart`'s registry.
///
/// **Adding a new brand:**
///   1. Create `lib/config/brands/my_brand.dart` exporting a `BrandProfile`.
///   2. Register it in `active_brand.dart`'s `_brands` map.
///   3. Build with `--dart-define=BRAND=my_brand`.
///
/// All theme tokens (`AppColors`, `AppTypography`) ultimately derive from
/// values declared here — this is the single brand-swap point.
@immutable
class BrandProfile {
  const BrandProfile({
    required this.name,
    required this.fontFamily,
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.primaryLighter,
    required this.black,
    required this.white,
  });

  /// Profile identifier (matches the BRAND dart-define value).
  final String name;

  /// Custom font family. `null` falls back to platform default. To use a
  /// custom font, register it in `pubspec.yaml` under `fonts:` and pass the
  /// family name here.
  final String? fontFamily;

  /// Primary brand color (Material `colorScheme.primary`).
  final Color primary;

  /// Darker primary used for pressed / hover states.
  final Color primaryDark;

  /// Lighter primary tint used for backgrounds / chips.
  final Color primaryLight;

  /// Lightest primary tint used for subtle surfaces.
  final Color primaryLighter;

  /// Brand black (may differ from `Color(0xFF000000)` for warmth).
  final Color black;

  /// Brand white (may differ from `Color(0xFFFFFFFF)`).
  final Color white;
}
