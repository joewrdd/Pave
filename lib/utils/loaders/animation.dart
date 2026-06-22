import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../theme/extensions/extensions.dart';

enum AnimationType { json, gif }

class AnimationLoaderWidget extends StatelessWidget {
  const AnimationLoaderWidget({
    super.key,
    required this.text,
    required this.animation,
    required this.animationType,
    this.showAction = false,
    this.actionText,
    this.onActionPressed,
  });

  final String text;
  final String animation;
  final AnimationType animationType;
  final bool showAction;
  final String? actionText;
  final VoidCallback? onActionPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (animationType == AnimationType.json)
            Lottie.asset(animation, width: context.screenWidth * 0.8)
          else if (animationType == AnimationType.gif)
            Image.asset(animation, width: context.screenWidth * 0.5),
          SizedBox(height: context.spacing.lg),
          Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: context.spacing.lg),
          if (showAction && actionText != null)
            SizedBox(
              width: 250,
              child: OutlinedButton(
                onPressed: onActionPressed,
                style: OutlinedButton.styleFrom(
                  backgroundColor: context.colors.primary,
                ),
                child: Text(
                  actionText!,
                  style: Theme.of(context).textTheme.bodyMedium!.apply(
                        color: context.appColors.neutralWhite,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
