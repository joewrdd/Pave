import 'package:flutter/material.dart';

import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// A tappable composer-styled entry that opens AI chat. Looks like an input but
/// is a button (the real composer lives in the chat screen).
class AskPaveBar extends StatelessWidget {
  const AskPaveBar({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PavePressable(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          context.spacing.md,
          context.spacing.smd,
          context.spacing.smd,
          context.spacing.smd,
        ),
        decoration: BoxDecoration(
          color: context.appColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(context.radii.full),
          border: Border.all(
            color: context.appColors.borderDefault,
            width: context.borders.thin,
          ),
        ),
        child: Row(
          children: [
            const PaveIcon(
              PaveIconShape.aiMark,
              size: 20,
              active: true,
              glow: true,
            ),
            SizedBox(width: context.spacing.sm),
            Expanded(
              child: Text(
                'Ask Pave for any kind of book…',
                style: context.textStyles.bodyMedium?.copyWith(
                  color: context.appColors.textMuted,
                ),
              ),
            ),
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: ConstantColors.neonVolt,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: PaveIcon(
                  PaveIconShape.send,
                  size: 16,
                  color: ConstantColors.chBlack,
                  style: PaveIconStyle.circuit,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
