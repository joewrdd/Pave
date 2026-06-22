import 'package:flutter/material.dart';

import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Animated Home header: the reactive companion + a greeting. The avatar
/// changes expression when the user picks a mood (driven by the controller).
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.greeting,
    required this.avatarState,
    this.moodSeed,
  });

  final String greeting;
  final PaveAvatarState avatarState;
  final Color? moodSeed;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        PaveAssistantAvatar(
          state: avatarState,
          size: 64,
          mood: moodSeed,
          showParticles: false,
        ),
        SizedBox(width: context.spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: context.textStyles.titleMedium?.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
              SizedBox(height: context.spacing.xxs),
              Text(
                'What do you feel like reading?',
                style: context.textStyles.headlineSmall?.copyWith(
                  color: context.appColors.neutralWhite,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
