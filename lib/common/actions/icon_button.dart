import 'package:flutter/material.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Circular icon button with optional shadow.
///
/// Defaults to `componentSizes.iconButtonSize` and theme-driven colors.
class CustomIconButton extends StatelessWidget {
  const CustomIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size,
    this.width,
    this.height,
    this.padding,
    this.iconBgColor,
    this.iconColor,
    this.dontAllowShadow = false,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final double? size;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final Color? iconBgColor;
  final Color? iconColor;
  final bool dontAllowShadow;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      splashColor: Colors.transparent,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      padding: padding ?? EdgeInsets.zero,
      constraints: const BoxConstraints(),
      icon: Container(
        width: width ?? context.componentSizes.iconButtonSize,
        height: height ?? context.componentSizes.iconButtonSize,
        decoration: BoxDecoration(
          color: iconBgColor ?? context.colors.surface,
          shape: BoxShape.circle,
          boxShadow: dontAllowShadow ? const [] : context.shadows.sm,
        ),
        child: Icon(
          icon,
          size: size ?? context.iconSizes.md,
          color: iconColor ?? context.appColors.iconPrimary,
        ),
      ),
      onPressed: onPressed,
    );
  }
}
