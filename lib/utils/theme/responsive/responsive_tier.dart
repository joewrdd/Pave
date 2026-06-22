/// Six-tier responsive scheme spanning mainstream phones, foldable inner
/// displays, and tablets up to iPad Pro 13" / Galaxy Tab Ultra.
///
/// Phone tiers (`small` / `medium` / `large`) match the designer's small /
/// medium / large columns. Tablet tiers split the >=600 dp range three ways
/// so foldable inner displays and iPad mini don't share values with iPad
/// Pro 13".
///
/// | Tier         | Width (dp)  | Examples                                           |
/// |--------------|-------------|----------------------------------------------------|
/// | small        | <= 375      | iPhone SE, iPhone 13 mini, Galaxy S24/25 (360)     |
/// | medium       | 376–429     | iPhone 13–16 (390/393/402), Pixel 6–9 (412),       |
/// |              |             | Z Fold 6 cover (~412), Z Flip cover/inner (~412)   |
/// | large        | 430–599     | iPhone Pro Max (430–440), Pixel Pro (448),         |
/// |              |             | Galaxy S25+/S25 Ultra (480)                        |
/// | miniTablet   | 600–767     | Galaxy Z Fold inner (~673–692), Pixel Fold inner   |
/// |              |             | (~673), OnePlus Open inner (~756), iPad mini (744) |
/// | tablet       | 768–959     | iPad / iPad Air 11" (820), iPad Pro 11" (834),     |
/// |              |             | Galaxy Tab S9/S10 (~800)                           |
/// | tabletLarge  | >= 960      | iPad Pro 13" M4 (1032), iPad Air 13" (1024),       |
/// |              |             | Galaxy Tab S Ultra (~1024+)                        |
///
/// Foldable fold/unfold transitions are a posture concern, not a tier
/// concern — handle via `MediaQueryData.displayFeatures` if a screen needs
/// pane-aware UX (list-detail etc.).
enum ResponsiveTier {
  small,
  medium,
  large,
  miniTablet,
  tablet,
  tabletLarge;

  /// Determine the tier from a logical-pixel screen width.
  static ResponsiveTier fromWidth(double width) {
    if (width <= 375) return ResponsiveTier.small;
    if (width <= 429) return ResponsiveTier.medium;
    if (width <= 599) return ResponsiveTier.large;
    if (width <= 767) return ResponsiveTier.miniTablet;
    if (width <= 959) return ResponsiveTier.tablet;
    return ResponsiveTier.tabletLarge;
  }

  /// True for any tablet-class tier.
  bool get isTablet =>
      this == ResponsiveTier.miniTablet ||
      this == ResponsiveTier.tablet ||
      this == ResponsiveTier.tabletLarge;

  bool get isPhone => !isTablet;
}
