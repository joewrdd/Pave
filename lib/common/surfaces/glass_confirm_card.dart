import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Glass-morphic confirmation modal card.
///
/// Floating modal with backdrop-filter blur, rounded corners, and a
/// drop-shadow. Use for destructive-action confirmations, terms accepts,
/// or any opt-in modal that benefits from the glass aesthetic.
class GlassConfirmCard extends StatelessWidget {
  const GlassConfirmCard({
    super.key,
    required this.child,
    this.minHeight,
    this.maxHeight,
    this.padding,
    this.blur,
  });

  final Widget child;
  final double? minHeight;
  final double? maxHeight;
  final EdgeInsetsGeometry? padding;
  final double? blur;

  @override
  Widget build(BuildContext context) {
    final layouts = context.appTheme.layouts;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: layouts.floatingGlassCardOuterInset,
      ),
      child: ClipRRect(
        borderRadius: context.radii.xlBorder,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: blur ?? context.blurs.medium,
            sigmaY: blur ?? context.blurs.medium,
          ),
          child: Container(
            constraints: BoxConstraints(
              minHeight: minHeight ?? layouts.glassConfirmCardMinHeight,
              maxHeight: maxHeight ?? layouts.glassConfirmCardMaxHeight,
            ),
            decoration: BoxDecoration(
              color: context.appColors.surfaceContainer
                  .withValues(alpha: context.opacity.subtle),
              borderRadius: context.radii.xlBorder,
              boxShadow: context.shadows.glassLight,
            ),
            padding: padding ?? EdgeInsets.all(context.spacing.lg),
            child: child,
          ),
        ),
      ),
    );
  }
}
