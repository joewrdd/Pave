import 'package:flutter/widgets.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';
import 'package:pave/utils/theme/responsive/responsive_tier.dart';

/// Feature-local layout dimensions for the bottom-nav module.
///
/// Icon-only floating nav (open_eats-style sliding selected pill) + a separate
/// circular "Ask Pave" AI button. Tier-aware via `forTier` + `.of(context)`.
class NavigationDimens {
  const NavigationDimens({
    required this.phoneBottomOverlap,
    required this.iconSize,
    required this.pillWidth,
    required this.pillHeight,
    required this.pillEdgeInset,
    required this.aiButtonSize,
    required this.aiIconSize,
  });

  /// How far below the bottom safe area the floating nav overlaps on phones.
  final double phoneBottomOverlap;

  /// Tab icon size.
  final double iconSize;

  /// The gliding neon "selected pill" behind the active icon (open_eats-style
  /// rounded pill, wider than tall — not a circle).
  final double pillWidth;
  final double pillHeight;

  /// Inset of the sliding pill from the bar's inner edges.
  final double pillEdgeInset;

  /// Diameter of the circular Ask-Pave button.
  final double aiButtonSize;
  final double aiIconSize;

  factory NavigationDimens.forTier(ResponsiveTier tier) {
    return switch (tier) {
      ResponsiveTier.small => const NavigationDimens(
          phoneBottomOverlap: 6,
          iconSize: 23,
          pillWidth: 54,
          pillHeight: 42,
          pillEdgeInset: 6,
          aiButtonSize: 58,
          aiIconSize: 23,
        ),
      ResponsiveTier.medium => const NavigationDimens(
          phoneBottomOverlap: 8,
          iconSize: 24,
          pillWidth: 58,
          pillHeight: 44,
          pillEdgeInset: 6,
          aiButtonSize: 60,
          aiIconSize: 24,
        ),
      ResponsiveTier.large => const NavigationDimens(
          phoneBottomOverlap: 10,
          iconSize: 25,
          pillWidth: 62,
          pillHeight: 46,
          pillEdgeInset: 7,
          aiButtonSize: 62,
          aiIconSize: 25,
        ),
      ResponsiveTier.miniTablet ||
      ResponsiveTier.tablet ||
      ResponsiveTier.tabletLarge =>
        const NavigationDimens(
          phoneBottomOverlap: 0,
          iconSize: 26,
          pillWidth: 66,
          pillHeight: 48,
          pillEdgeInset: 8,
          aiButtonSize: 64,
          aiIconSize: 26,
        ),
    };
  }

  static NavigationDimens of(BuildContext context) =>
      NavigationDimens.forTier(context.currentTier);
}
