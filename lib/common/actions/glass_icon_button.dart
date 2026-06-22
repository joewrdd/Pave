import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Configurable glass-morphism circular button.
///
/// Backdrop-filter blur + optional shadow. Used for floating actions over
/// hero images / glassmorphic top bars.
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.size,
    this.width,
    this.height,
    this.blur,
    this.shadow,
    this.isDisabled = false,
    this.disabledOpacity = 0.4,
    this.showBlur = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final double? size;
  final double? width;
  final double? height;
  final double? blur;
  final List<BoxShadow>? shadow;
  final bool isDisabled;
  final double disabledOpacity;
  final bool showBlur;

  @override
  Widget build(BuildContext context) {
    final effectiveSize = size;
    final effectiveWidth = effectiveSize ?? width ?? context.componentSizes.iconButtonSize;
    final effectiveHeight = effectiveSize ?? height ?? context.componentSizes.iconButtonSize;
    final effectiveBlur = blur ?? 16.0;
    final effectiveShadow = shadow ?? context.shadows.navButton;

    final circle = Container(
      width: effectiveWidth,
      height: effectiveHeight,
      decoration: BoxDecoration(
        boxShadow: effectiveShadow,
        color: color,
        shape: BoxShape.circle,
      ),
      child: Center(child: child),
    );

    final blurredCircle = showBlur && effectiveBlur > 0
        ? ClipRRect(
            borderRadius: BorderRadius.circular(context.radii.full),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: effectiveBlur,
                sigmaY: effectiveBlur,
              ),
              child: circle,
            ),
          )
        : circle;

    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Opacity(
        opacity: isDisabled ? disabledOpacity : 1.0,
        child: blurredCircle,
      ),
    );
  }
}
