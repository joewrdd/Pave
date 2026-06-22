import 'package:flutter/material.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Pill button shown in `EmptyStateWidget`.
class EmptyStateButton extends StatelessWidget {
  const EmptyStateButton({
    super.key,
    required this.onPressed,
    required this.buttonText,
  });

  final VoidCallback onPressed;
  final String buttonText;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: context.appColors.textPrimary,
        foregroundColor: context.appColors.neutralWhite,
        shape: RoundedRectangleBorder(borderRadius: context.radii.fullBorder),
        padding: EdgeInsets.symmetric(
          horizontal: context.spacing.lg,
          vertical: context.spacing.md,
        ),
      ),
      child: Text(buttonText, style: context.textStyles.labelLarge),
    );
  }
}
