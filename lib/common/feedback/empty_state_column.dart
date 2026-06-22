import 'package:flutter/material.dart';

import 'package:pave/common/actions/empty_state_button.dart';
import 'package:pave/utils/theme/extensions/extensions.dart';

/// Centered empty-state placeholder: title + description + CTA.
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    required this.title,
    required this.description,
    required this.onPressed,
    required this.buttonText,
  });

  final String title;
  final String description;
  final VoidCallback onPressed;
  final String buttonText;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: context.textStyles.titleLarge?.copyWith(
              color: context.appColors.slate500,
              letterSpacing: -0.2,
            ),
          ),
          SizedBox(height: context.spacing.base),
          Text(
            description,
            textAlign: TextAlign.center,
            style: context.textStyles.labelMedium?.copyWith(
              color: context.appColors.slate400,
            ),
          ),
          SizedBox(height: context.spacing.lg),
          EmptyStateButton(onPressed: onPressed, buttonText: buttonText),
        ],
      ),
    );
  }
}
