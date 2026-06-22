import 'package:flutter/material.dart';

import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/ui/shared/widgets/pave_text.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Branded placeholder for a tab/feature that isn't built yet. Keeps the app
/// boot-able and on-identity during early phases — replaced by the real screen
/// in its phase. Never ship this in a finished feature.
class PavePhaseStub extends StatelessWidget {
  const PavePhaseStub({
    super.key,
    required this.title,
    required this.message,
    this.overline = 'Coming together',
    this.avatarState = PaveAvatarState.curious,
    this.mood,
  });

  final String title;
  final String message;
  final String overline;
  final PaveAvatarState avatarState;
  final Color? mood;

  @override
  Widget build(BuildContext context) {
    return PaveGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.screenPadding),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PaveAssistantAvatar(
                    state: avatarState,
                    size: 132,
                    mood: mood,
                  ),
                  SizedBox(height: context.spacing.xl),
                  PaveSectionLabel(overline),
                  SizedBox(height: context.spacing.sm),
                  Text(
                    title,
                    style: context.textStyles.displayLarge?.copyWith(
                      color: context.appColors.neutralWhite,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: context.spacing.sm),
                  Text(
                    message,
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
