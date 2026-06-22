import 'package:flutter/material.dart';

import '../custom/text_theme.dart';
import '../responsive/responsive_tier.dart';
import 'app_theme.dart';
import 'tokens/app_blurs.dart';
import 'tokens/app_borders.dart';
import 'tokens/app_colors.dart';
import 'tokens/app_component_sizes.dart';
import 'tokens/app_glows.dart';
import 'tokens/app_gradients.dart';
import 'tokens/app_icon_sizes.dart';
import 'tokens/app_motion.dart';
import 'tokens/app_opacity.dart';
import 'tokens/app_radii.dart';
import 'tokens/app_shadows.dart';
import 'tokens/app_spacing.dart';

/// `BuildContext` getters for theme tokens.
///
/// Lets widgets read `context.appColors.textPrimary` etc. without dragging
/// in `Theme.of(context).extension<AppColors>()!` boilerplate everywhere.
extension ThemeContext on BuildContext {
  // === Material theme passthrough ===
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;

  // === Token primitives ===
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  AppRadii get radii => Theme.of(this).extension<AppRadii>()!;
  AppShadows get shadows => Theme.of(this).extension<AppShadows>()!;
  AppComponentSizes get componentSizes =>
      Theme.of(this).extension<AppComponentSizes>()!;
  AppIconSizes get iconSizes => Theme.of(this).extension<AppIconSizes>()!;
  AppBorders get borders => Theme.of(this).extension<AppBorders>()!;
  AppBlurs get blurs => Theme.of(this).extension<AppBlurs>()!;
  AppMotion get motion => Theme.of(this).extension<AppMotion>()!;
  AppOpacity get opacity => Theme.of(this).extension<AppOpacity>()!;
  AppTypography get appTypography =>
      Theme.of(this).extension<AppTypography>()!;

  // === Expressive bloom tokens (AI / mood surfaces only) ===
  AppGradients get gradients => Theme.of(this).extension<AppGradients>()!;
  AppGlows get glows => Theme.of(this).extension<AppGlows>()!;

  // === Outer cross-cutting extension ===
  AppTheme get appTheme => Theme.of(this).extension<AppTheme>()!;

  // === Brightness shortcut ===
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// True when the user has asked the OS to minimize motion. Looping/entrance
  /// animations should fall back to a static frame when this is set (WCAG 2.3.3).
  bool get reduceMotion => MediaQuery.of(this).disableAnimations;
}

/// Responsive helpers on `BuildContext`.
extension ResponsiveContext on BuildContext {
  // === Screen size ===
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  Size get screenSize => MediaQuery.of(this).size;

  // === Safe area ===
  double get topSafeArea => MediaQuery.of(this).padding.top;
  double get bottomSafeArea => MediaQuery.of(this).padding.bottom;

  // === Keyboard ===
  double get keyboardHeight => MediaQuery.of(this).viewInsets.bottom;

  // === Tier ===
  ResponsiveTier get currentTier => ResponsiveTier.fromWidth(screenWidth);

  bool get isSmallPhone => currentTier == ResponsiveTier.small;
  bool get isPhone => currentTier.isPhone;
  bool get isTablet => currentTier.isTablet;

  // === Responsive selector ===
  T responsive<T>({required T phone, T? tablet}) {
    if (isTablet && tablet != null) return tablet;
    return phone;
  }

  // === Layout helpers ===
  /// Adaptive top-bar top padding: `spacing.lg` reduced by 30% of safeArea,
  /// clamped between `spacing.sm` and `spacing.lg`.
  double get topBarTopPadding {
    final safeTop = topSafeArea;
    final target = spacing.lg;
    return (target - safeTop * 0.3).clamp(spacing.sm, target);
  }

  // === Screen padding ===
  double get screenPadding =>
      Theme.of(this).extension<AppSpacing>()!.screenPadding;
}
