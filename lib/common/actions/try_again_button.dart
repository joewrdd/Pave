import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Pill button shown in `TryAgainWidget`.
class TryAgainButton extends StatelessWidget {
  const TryAgainButton({
    super.key,
    required this.onPressed,
    this.buttonText = 'Try Again',
  });

  final VoidCallback onPressed;
  final String buttonText;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(LucideIcons.refreshCw, size: context.iconSizes.sm),
      label: Text(buttonText, style: context.textStyles.labelLarge),
      style: ElevatedButton.styleFrom(
        backgroundColor: context.appColors.textPrimary,
        foregroundColor: context.appColors.neutralWhite,
        shape: RoundedRectangleBorder(borderRadius: context.radii.fullBorder),
        padding: EdgeInsets.symmetric(
          horizontal: context.spacing.lg,
          vertical: context.spacing.md,
        ),
      ),
    );
  }
}
