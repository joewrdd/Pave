import 'package:flutter/material.dart';

import '../extensions/tokens/app_colors.dart';
import '../extensions/tokens/app_icon_sizes.dart';

/// **§5 fix vs open_eats:** AppBar foreground color now derives from the
/// theme token (`colors.iconPrimary`) instead of hardcoded `neutralWhite`.
/// open_eats's hardcoded white assumed every screen had an image header;
/// the starter must work for plain (non-image) screens too.
class CustomAppBarTheme {
  CustomAppBarTheme._();

  static AppBarTheme forTokens({
    required Brightness brightness,
    required AppIconSizes iconSizes,
    required TextTheme textTheme,
    required AppColors colors,
  }) {
    final foreground = colors.iconPrimary;

    return AppBarTheme(
      elevation: 0.0,
      centerTitle: false,
      scrolledUnderElevation: 0.0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      iconTheme: IconThemeData(color: foreground, size: iconSizes.md),
      actionsIconTheme: IconThemeData(color: foreground, size: iconSizes.md),
      titleTextStyle: textTheme.titleLarge?.copyWith(color: foreground),
    );
  }
}
