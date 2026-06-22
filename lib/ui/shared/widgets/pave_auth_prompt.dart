import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:pave/routes/routes.dart';
import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/ui/shared/widgets/pave_buttons.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// The account gate. Saving and the reader profile are account-only; when a
/// guest reaches for them, this sheet invites them to create an account without
/// blocking the rest of the app. Their library always stays on-device.
abstract final class PaveAuthPrompt {
  static bool _open = false;

  /// Shows the sign-in sheet. [title]/[message] tailor the copy to the action
  /// (e.g. saving a book). Returns when dismissed.
  static Future<void> show({
    String title = 'Save to your shelf',
    String message =
        'Create an account to save books, earn your Reader DNA, and let Pave '
            'learn your taste. Your library stays on your device.',
  }) async {
    if (_open) return;
    _open = true;
    HapticFeedback.lightImpact();
    await Get.bottomSheet<void>(
      _AuthPromptSheet(title: title, message: message),
      isScrollControlled: true,
      enableDrag: false,
      barrierColor: ConstantColors.chBlack.withValues(alpha: 0.6),
      backgroundColor: Colors.transparent,
    );
    _open = false;
  }
}

class _AuthPromptSheet extends StatelessWidget {
  const _AuthPromptSheet({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final gutter = context.screenPadding;
    return Container(
      decoration: BoxDecoration(
        color: context.appColors.surfaceContainer,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.radii.xl),
        ),
        border: Border.all(
          color: context.appColors.borderDefault,
          width: context.borders.thin,
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            gutter,
            context.spacing.sm,
            gutter,
            context.spacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: EdgeInsets.only(bottom: context.spacing.lg),
                decoration: BoxDecoration(
                  color: context.appColors.borderDefault,
                  borderRadius: BorderRadius.circular(context.radii.full),
                ),
              ),
              const PaveAssistantAvatar(
                state: PaveAvatarState.happy,
                size: 84,
                showParticles: false,
              ),
              SizedBox(height: context.spacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.textStyles.headlineSmall?.copyWith(
                  color: context.appColors.neutralWhite,
                ),
              ),
              SizedBox(height: context.spacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.textStyles.bodySmall?.copyWith(
                  color: context.appColors.textSecondary,
                  height: 1.5,
                  letterSpacing: -1,
                ),
              ),
              SizedBox(height: context.spacing.xl),
              PaveButton.neon(
                label: 'Create account or sign in',
                expand: true,
                onTap: () {
                  Get.back<void>();
                  Get.toNamed<void>(CustomRoutes.gettingStarted);
                },
              ),
              SizedBox(height: context.spacing.sm),
              PavePressable(
                onTap: () => Get.back<void>(),
                child: Padding(
                  padding: EdgeInsets.all(context.spacing.sm),
                  child: Text(
                    'Not now',
                    style: context.textStyles.labelMedium?.copyWith(
                      color: context.appColors.textMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
