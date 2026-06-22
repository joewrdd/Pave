import 'package:flutter/material.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Tappable form-row container — looks like a `TextFormField` but opens
/// a picker / sheet on tap. Used for date / address / option pickers.
class TappableFormContainer extends StatelessWidget {
  const TappableFormContainer({
    super.key,
    required this.title,
    this.value,
    this.placeholder,
    this.onTap,
    this.suffixIcon,
    this.isError = false,
  });

  final String title;
  final String? value;
  final String? placeholder;
  final VoidCallback? onTap;
  final Widget? suffixIcon;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.isNotEmpty;
    return InkWell(
      onTap: onTap,
      borderRadius: context.radii.mdBorder,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.spacing.mds,
          vertical: context.spacing.textField,
        ),
        decoration: BoxDecoration(
          color: context.appColors.slate100,
          borderRadius: context.radii.mdBorder,
          border: Border.all(
            color: isError
                ? context.colors.error
                : context.appColors.slate200,
            width: context.borders.thin,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: context.textStyles.bodySmall?.copyWith(
                      color: context.appColors.slate500,
                    ),
                  ),
                  if (hasValue || (placeholder != null && placeholder!.isNotEmpty))
                    Padding(
                      padding: EdgeInsets.only(top: context.spacing.xxs),
                      child: Text(
                        hasValue ? value! : placeholder!,
                        style: context.textStyles.bodyMedium?.copyWith(
                          color: hasValue
                              ? context.appColors.textPrimary
                              : context.appColors.textMuted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (suffixIcon != null) ...[
              SizedBox(width: context.spacing.sm),
              suffixIcon!,
            ],
          ],
        ),
      ),
    );
  }
}
