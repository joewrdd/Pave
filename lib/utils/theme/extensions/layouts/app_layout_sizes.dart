import '../../responsive/responsive_tier.dart';

/// Tier-aware layout dimensions for cross-cutting primitives.
///
/// **§5 cleanup vs open_eats:** Removed feature-specific tokens that violated
/// the litmus test ("if I delete this feature, does this token go with it?
/// YES → feature-local"). Surviving tokens are TRULY cross-cutting.
///
/// **Removed from open_eats:**
///   - `microDropCardHeight`, `microDropTwoStackChipSize` (and friends) — drop-card domain.
///   - `menuItemTileThumbnailSize` — menu-item domain.
///   - `hostAvatarSize` — host-listing domain.
///   - `nutritionCircleSize` — nutrition domain.
///   - `commerceButtonHeight` — commerce-flow domain.
///   - `specialInstructionsHeight` — order-detail domain.
///   - All `MicroDropStackLayouts` placement geometry.
///
/// **Kept (cross-cutting):**
///   - Top bar dims, glass card / floating menu / picker dims, narrow-empty insets,
///     auth-onboarding column width, tablet column max width, scroll clearance.
///
/// Widgets read these via `context.appTheme.layouts.<token>`.
class AppLayoutSizes {
  const AppLayoutSizes({
    required this.glassConfirmCardMinHeight,
    required this.glassConfirmCardMaxHeight,
    required this.floatingGlassCardOuterInset,
    required this.narrowEmptyStateInset,
    required this.pickerOptionTileHeight,
    required this.topBarHeight,
    required this.topBarAvatarSize,
    required this.authOnboardingTitleMaxWidth,
    required this.floatingMenuWidth,
    required this.floatingMenuIconSize,
    required this.floatingMenuCheckSize,
    required this.glassConfirmIconCircleSize,
    required this.tabletColumnMaxWidth,
    required this.floatingCtaScrollClearance,
  });

  final double glassConfirmCardMinHeight;
  final double glassConfirmCardMaxHeight;
  final double floatingGlassCardOuterInset;
  final double narrowEmptyStateInset;
  final double pickerOptionTileHeight;
  final double topBarHeight;
  final double topBarAvatarSize;
  final double authOnboardingTitleMaxWidth;
  final double floatingMenuWidth;
  final double floatingMenuIconSize;
  final double floatingMenuCheckSize;
  final double glassConfirmIconCircleSize;
  final double tabletColumnMaxWidth;
  final double floatingCtaScrollClearance;

  factory AppLayoutSizes.forTier(ResponsiveTier tier) {
    return switch (tier) {
      ResponsiveTier.small => const AppLayoutSizes(
          glassConfirmCardMinHeight: 240,
          glassConfirmCardMaxHeight: 320,
          floatingGlassCardOuterInset: 12,
          narrowEmptyStateInset: 32,
          pickerOptionTileHeight: 64,
          topBarHeight: 42,
          topBarAvatarSize: 42,
          authOnboardingTitleMaxWidth: 280,
          floatingMenuWidth: 198,
          floatingMenuIconSize: 15,
          floatingMenuCheckSize: 12,
          glassConfirmIconCircleSize: 28,
          tabletColumnMaxWidth: 380,
          floatingCtaScrollClearance: 160,
        ),
      ResponsiveTier.medium => const AppLayoutSizes(
          glassConfirmCardMinHeight: 248,
          glassConfirmCardMaxHeight: 328,
          floatingGlassCardOuterInset: 12,
          narrowEmptyStateInset: 32,
          pickerOptionTileHeight: 72,
          topBarHeight: 45,
          topBarAvatarSize: 45,
          authOnboardingTitleMaxWidth: 300,
          floatingMenuWidth: 198,
          floatingMenuIconSize: 15,
          floatingMenuCheckSize: 12,
          glassConfirmIconCircleSize: 28,
          tabletColumnMaxWidth: 380,
          floatingCtaScrollClearance: 160,
        ),
      ResponsiveTier.large => const AppLayoutSizes(
          glassConfirmCardMinHeight: 256,
          glassConfirmCardMaxHeight: 336,
          floatingGlassCardOuterInset: 12,
          narrowEmptyStateInset: 32,
          pickerOptionTileHeight: 78,
          topBarHeight: 48,
          topBarAvatarSize: 48,
          authOnboardingTitleMaxWidth: 320,
          floatingMenuWidth: 198,
          floatingMenuIconSize: 15,
          floatingMenuCheckSize: 12,
          glassConfirmIconCircleSize: 28,
          tabletColumnMaxWidth: 380,
          floatingCtaScrollClearance: 160,
        ),
      ResponsiveTier.miniTablet => const AppLayoutSizes(
          glassConfirmCardMinHeight: 262,
          glassConfirmCardMaxHeight: 342,
          floatingGlassCardOuterInset: 16,
          narrowEmptyStateInset: 48,
          pickerOptionTileHeight: 83,
          topBarHeight: 51,
          topBarAvatarSize: 51,
          authOnboardingTitleMaxWidth: 350,
          floatingMenuWidth: 198,
          floatingMenuIconSize: 15,
          floatingMenuCheckSize: 12,
          glassConfirmIconCircleSize: 28,
          tabletColumnMaxWidth: 380,
          floatingCtaScrollClearance: 240,
        ),
      ResponsiveTier.tablet => const AppLayoutSizes(
          glassConfirmCardMinHeight: 268,
          glassConfirmCardMaxHeight: 348,
          floatingGlassCardOuterInset: 16,
          narrowEmptyStateInset: 48,
          pickerOptionTileHeight: 88,
          topBarHeight: 54,
          topBarAvatarSize: 54,
          authOnboardingTitleMaxWidth: 380,
          floatingMenuWidth: 198,
          floatingMenuIconSize: 15,
          floatingMenuCheckSize: 12,
          glassConfirmIconCircleSize: 28,
          tabletColumnMaxWidth: 420,
          floatingCtaScrollClearance: 240,
        ),
      ResponsiveTier.tabletLarge => const AppLayoutSizes(
          glassConfirmCardMinHeight: 280,
          glassConfirmCardMaxHeight: 360,
          floatingGlassCardOuterInset: 24,
          narrowEmptyStateInset: 64,
          pickerOptionTileHeight: 98,
          topBarHeight: 60,
          topBarAvatarSize: 60,
          authOnboardingTitleMaxWidth: 440,
          floatingMenuWidth: 198,
          floatingMenuIconSize: 15,
          floatingMenuCheckSize: 12,
          glassConfirmIconCircleSize: 28,
          tabletColumnMaxWidth: 520,
          floatingCtaScrollClearance: 240,
        ),
    };
  }

  AppLayoutSizes copyWith({
    double? glassConfirmCardMinHeight,
    double? glassConfirmCardMaxHeight,
    double? floatingGlassCardOuterInset,
    double? narrowEmptyStateInset,
    double? pickerOptionTileHeight,
    double? topBarHeight,
    double? topBarAvatarSize,
    double? authOnboardingTitleMaxWidth,
    double? floatingMenuWidth,
    double? floatingMenuIconSize,
    double? floatingMenuCheckSize,
    double? glassConfirmIconCircleSize,
    double? tabletColumnMaxWidth,
    double? floatingCtaScrollClearance,
  }) {
    return AppLayoutSizes(
      glassConfirmCardMinHeight:
          glassConfirmCardMinHeight ?? this.glassConfirmCardMinHeight,
      glassConfirmCardMaxHeight:
          glassConfirmCardMaxHeight ?? this.glassConfirmCardMaxHeight,
      floatingGlassCardOuterInset:
          floatingGlassCardOuterInset ?? this.floatingGlassCardOuterInset,
      narrowEmptyStateInset:
          narrowEmptyStateInset ?? this.narrowEmptyStateInset,
      pickerOptionTileHeight:
          pickerOptionTileHeight ?? this.pickerOptionTileHeight,
      topBarHeight: topBarHeight ?? this.topBarHeight,
      topBarAvatarSize: topBarAvatarSize ?? this.topBarAvatarSize,
      authOnboardingTitleMaxWidth:
          authOnboardingTitleMaxWidth ?? this.authOnboardingTitleMaxWidth,
      floatingMenuWidth: floatingMenuWidth ?? this.floatingMenuWidth,
      floatingMenuIconSize: floatingMenuIconSize ?? this.floatingMenuIconSize,
      floatingMenuCheckSize:
          floatingMenuCheckSize ?? this.floatingMenuCheckSize,
      glassConfirmIconCircleSize:
          glassConfirmIconCircleSize ?? this.glassConfirmIconCircleSize,
      tabletColumnMaxWidth: tabletColumnMaxWidth ?? this.tabletColumnMaxWidth,
      floatingCtaScrollClearance:
          floatingCtaScrollClearance ?? this.floatingCtaScrollClearance,
    );
  }

  AppLayoutSizes lerp(AppLayoutSizes? other, double t) {
    if (other == null) return this;
    return AppLayoutSizes(
      glassConfirmCardMinHeight: _lerp(
        glassConfirmCardMinHeight,
        other.glassConfirmCardMinHeight,
        t,
      ),
      glassConfirmCardMaxHeight: _lerp(
        glassConfirmCardMaxHeight,
        other.glassConfirmCardMaxHeight,
        t,
      ),
      floatingGlassCardOuterInset: _lerp(
        floatingGlassCardOuterInset,
        other.floatingGlassCardOuterInset,
        t,
      ),
      narrowEmptyStateInset:
          _lerp(narrowEmptyStateInset, other.narrowEmptyStateInset, t),
      pickerOptionTileHeight:
          _lerp(pickerOptionTileHeight, other.pickerOptionTileHeight, t),
      topBarHeight: _lerp(topBarHeight, other.topBarHeight, t),
      topBarAvatarSize: _lerp(topBarAvatarSize, other.topBarAvatarSize, t),
      authOnboardingTitleMaxWidth: _lerp(
        authOnboardingTitleMaxWidth,
        other.authOnboardingTitleMaxWidth,
        t,
      ),
      floatingMenuWidth: _lerp(floatingMenuWidth, other.floatingMenuWidth, t),
      floatingMenuIconSize:
          _lerp(floatingMenuIconSize, other.floatingMenuIconSize, t),
      floatingMenuCheckSize:
          _lerp(floatingMenuCheckSize, other.floatingMenuCheckSize, t),
      glassConfirmIconCircleSize: _lerp(
        glassConfirmIconCircleSize,
        other.glassConfirmIconCircleSize,
        t,
      ),
      tabletColumnMaxWidth:
          _lerp(tabletColumnMaxWidth, other.tabletColumnMaxWidth, t),
      floatingCtaScrollClearance: _lerp(
        floatingCtaScrollClearance,
        other.floatingCtaScrollClearance,
        t,
      ),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
