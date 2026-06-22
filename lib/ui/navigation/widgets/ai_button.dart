import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:pave/ui/navigation/dimens/navigation_dimens.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/theme/extensions/extensions.dart';

/// The circular "Ask Pave" button beside the nav — the primary entry into AI
/// chat. Dark glass + neon border + neon glow + a glowing spark icon.
class AiButton extends StatelessWidget {
  const AiButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final dims = NavigationDimens.of(context);

    return PavePressable(
      onTap: onPressed,
      scale: 0.9,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: context.shadows.navBar,
        ),
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: context.blurs.medium,
              sigmaY: context.blurs.medium,
            ),
            child: Container(
              width: dims.aiButtonSize,
              height: dims.aiButtonSize,
              decoration: BoxDecoration(
                color: context.appColors.surfaceContainer
                    .withValues(alpha: context.opacity.glassStrong),
                shape: BoxShape.circle,
                border: Border.all(
                  color: context.appColors.borderDefault,
                  width: context.borders.thin,
                ),
              ),
              child: Center(
                child: PaveIcon(
                  PaveIconShape.aiMark,
                  size: dims.aiIconSize,
                  active: true,
                  glow: true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
