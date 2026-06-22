import '../extensions/tokens/app_spacing.dart';
import 'responsive_tier.dart';

/// Builds tier-specific [AppSpacing].
class ResponsiveSpacingBuilder {
  ResponsiveSpacingBuilder._();

  static AppSpacing build(ResponsiveTier tier) {
    final double screenPadding = switch (tier) {
      ResponsiveTier.small ||
      ResponsiveTier.medium ||
      ResponsiveTier.large =>
        16.0,
      ResponsiveTier.miniTablet || ResponsiveTier.tablet => 24.0,
      ResponsiveTier.tabletLarge => 32.0,
    };

    if (tier.isTablet) {
      return AppSpacing(
        xxs: 2.0,
        xs: 5.0,
        sm: 10.0,
        smd: 12.0,
        base: 14.0,
        mds: 17.0,
        md: 19.0,
        mdd: 24.0,
        lg: 29.0,
        lgg: 33.0,
        xl: 38.0,
        xxl: 48.0,
        textField: 22.0,
        screenPadding: screenPadding,
      );
    }
    return AppSpacing(screenPadding: screenPadding);
  }
}
