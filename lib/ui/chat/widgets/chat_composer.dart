import 'package:flutter/material.dart';

import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// The chat input: a glowing neon-trimmed field + a neon send button.
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.active,
    required this.canSend,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool active;
  final bool canSend;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        context.spacing.md,
        context.spacing.xs,
        context.spacing.xs,
        context.spacing.xs,
      ),
      decoration: BoxDecoration(
        color: context.appColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(context.radii.full),
        border: Border.all(
          color: active
              ? ConstantColors.neonVolt.withValues(alpha: 0.6)
              : context.appColors.borderDefault,
          width: context.borders.thin,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) {
                if (canSend) onSend();
              },
              cursorColor: ConstantColors.neonVolt,
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.appColors.textPrimary,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  vertical: context.spacing.sm,
                ),
                hintText: 'Ask Pave for any kind of book…',
                hintStyle: context.textStyles.bodyMedium?.copyWith(
                  color: context.appColors.textMuted,
                ),
              ),
            ),
          ),
          SizedBox(width: context.spacing.xs),
          Semantics(
            button: true,
            enabled: canSend,
            label: 'Send message',
            child: PavePressable(
              onTap: canSend ? onSend : null,
              scale: 0.85,
              child: SizedBox.square(
                dimension: 44,
                child: Center(
                  child: Opacity(
                    opacity: canSend ? 1 : 0.45,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: ConstantColors.neonVolt,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: PaveIcon(
                          PaveIconShape.send,
                          size: 18,
                          color: ConstantColors.chBlack,
                          style: PaveIconStyle.circuit,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
