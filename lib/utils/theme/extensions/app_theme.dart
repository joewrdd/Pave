import 'package:flutter/material.dart';

import '../responsive/responsive_tier.dart';
import 'layouts/app_layout_sizes.dart';

/// Outer [ThemeExtension] that bundles cross-cutting layout-side theme
/// objects.
///
/// Pattern (Moon / forui-inspired): a single registered ThemeExtension holds
/// nested immutable theme classes (NOT themselves ThemeExtensions) so adding
/// a new layout domain is one field — not a new registration in `theme.dart`.
///
/// **§5 cleanup vs open_eats:** dropped `AppMicroDropStackLayouts` (domain).
/// The pattern of declarative geometry tokens can be re-introduced in feature
/// modules if any need it.
///
/// Primitives (colors, spacing, radii, shadows, icon sizes, component sizes,
/// motion, opacity, borders, blurs) stay registered as their own
/// ThemeExtensions in `tokens/`.
///
/// Read layout tokens via:
///   `context.appTheme.layouts.topBarHeight`
class AppTheme extends ThemeExtension<AppTheme> {
  const AppTheme({required this.layouts});

  final AppLayoutSizes layouts;

  factory AppTheme.forTier(ResponsiveTier tier) =>
      AppTheme(layouts: AppLayoutSizes.forTier(tier));

  @override
  AppTheme copyWith({AppLayoutSizes? layouts}) {
    return AppTheme(layouts: layouts ?? this.layouts);
  }

  @override
  AppTheme lerp(AppTheme? other, double t) {
    if (other == null) return this;
    return AppTheme(layouts: layouts.lerp(other.layouts, t));
  }
}
