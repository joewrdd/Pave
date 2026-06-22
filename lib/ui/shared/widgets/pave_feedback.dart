import 'package:flutter/material.dart';

import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/ui/shared/widgets/pave_buttons.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Designed empty state — the companion + a message, never a bare "no results".
/// Used across search / saved / home when there's nothing to show.
class PaveEmptyState extends StatelessWidget {
  const PaveEmptyState({
    super.key,
    required this.title,
    this.message,
    this.avatarState = PaveAvatarState.curious,
    this.mood,
    this.ctaLabel,
    this.onCta,
  });

  final String title;
  final String? message;
  final PaveAvatarState avatarState;
  final Color? mood;
  final String? ctaLabel;
  final VoidCallback? onCta;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PaveAssistantAvatar(state: avatarState, size: 116, mood: mood),
            SizedBox(height: context.spacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textStyles.headlineSmall?.copyWith(
                color: context.appColors.textPrimary,
              ),
            ),
            if (message != null) ...[
              SizedBox(height: context.spacing.sm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: context.textStyles.bodyMedium?.copyWith(
                  color: context.appColors.textSecondary,
                ),
              ),
            ],
            if (ctaLabel != null && onCta != null) ...[
              SizedBox(height: context.spacing.lg),
              PaveButton.ghost(label: ctaLabel!, onTap: onCta),
            ],
          ],
        ),
      ),
    );
  }
}

/// Friendly error state — error-faced companion, a short human message, and a
/// neon "try again". Never shows a raw exception.
class PaveErrorState extends StatelessWidget {
  const PaveErrorState({
    super.key,
    this.title = 'That didn\'t go through',
    this.message = 'Something hiccuped on the way. Let\'s try again.',
    this.onRetry,
    this.retryLabel = 'Try again',
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PaveAssistantAvatar(
              state: PaveAvatarState.error,
              size: 116,
            ),
            SizedBox(height: context.spacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textStyles.headlineSmall?.copyWith(
                color: context.appColors.textPrimary,
              ),
            ),
            SizedBox(height: context.spacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
            if (onRetry != null) ...[
              SizedBox(height: context.spacing.lg),
              PaveButton.neon(label: retryLabel, onTap: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}
