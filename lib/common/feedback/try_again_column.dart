import 'package:flutter/material.dart';

import 'package:pave/common/actions/try_again_button.dart';
import 'package:pave/utils/theme/extensions/extensions.dart';

/// Error / retry placeholder: title + description + try-again CTA.
class TryAgainWidget extends StatelessWidget {
  const TryAgainWidget({
    super.key,
    required this.title,
    required this.description,
    required this.onPressed,
    this.buttonText = 'Try Again',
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
          TryAgainButton(onPressed: onPressed, buttonText: buttonText),
        ],
      ),
    );
  }
}
