import 'package:flutter/material.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Square icon container with rounded corners — used as a tappable
/// secondary surface (e.g., quick-action tiles).
class IconContainer extends StatelessWidget {
  const IconContainer({
    super.key,
    required this.icon,
    this.onTap,
    this.size,
    this.iconSize,
    this.background,
    this.iconColor,
    this.radius,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double? size;
  final double? iconSize;
  final Color? background;
  final Color? iconColor;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final boxSize = size ?? context.componentSizes.iconButtonSize;
    return InkWell(
      onTap: onTap,
      borderRadius:
          BorderRadius.circular(radius ?? context.radii.md),
      child: Container(
        width: boxSize,
        height: boxSize,
        decoration: BoxDecoration(
          color: background ?? context.appColors.slate100,
          borderRadius: BorderRadius.circular(radius ?? context.radii.md),
        ),
        child: Icon(
          icon,
          size: iconSize ?? context.iconSizes.md,
          color: iconColor ?? context.appColors.iconPrimary,
        ),
      ),
    );
  }
}
