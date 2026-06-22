import 'package:flutter/material.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Pill-shape `TextButton` with loading state.
///
/// Used for primary CTAs that need to swap a label for a spinner mid-flight.
class CustomContainerWidget extends StatelessWidget {
  const CustomContainerWidget({
    super.key,
    required this.text,
    required this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.textColor,
    this.enabled = true,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? textColor;
  final bool enabled;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final height = context.componentSizes.buttonHeightLg;
    return Opacity(
      opacity: enabled || isLoading ? 1.0 : context.opacity.disabled,
      child: TextButton(
        onPressed: enabled && !isLoading ? onTap : null,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
          minimumSize: Size(double.infinity, height),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: context.radii.fullBorder,
            side: borderColor != null
                ? BorderSide(color: borderColor!)
                : BorderSide.none,
          ),
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
        ),
        child: Builder(
          builder: (context) {
            final effectiveColor = textColor ?? IconTheme.of(context).color;
            if (isLoading) {
              return SizedBox(
                width: context.iconSizes.md,
                height: context.iconSizes.md,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: effectiveColor,
                ),
              );
            }
            return Text(
              text,
              style: context.textStyles.labelLarge?.copyWith(
                color: effectiveColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );
          },
        ),
      ),
    );
  }
}
