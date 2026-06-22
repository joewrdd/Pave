import 'package:pave/config/build_config.dart';

import 'brand_profile.dart';
import 'default.dart';

/// Resolved brand profile for the current build.
///
/// Selection works in two steps:
///   1. `BuildConfig.brand` reads the `BRAND` dart-define (default: `default`).
///   2. The string maps to a `BrandProfile` via the [_brands] registry below.
///   3. Falls back to [defaultBrand] if the BRAND value isn't registered.
///
/// To add a new brand:
///   1. `lib/config/brands/<brand>.dart` exporting a top-level `<brand>Brand`.
///   2. Add `'<brand>': <brand>Brand` to the [_brands] map.
///   3. Build with `--dart-define=BRAND=<brand>`.
const Map<String, BrandProfile> _brands = <String, BrandProfile>{
  'default': defaultBrand,
  // 'my_brand': myBrand,
};

/// The brand profile that drives the theme system at runtime.
final BrandProfile activeBrand = _brands[BuildConfig.brand] ?? defaultBrand;
