import 'package:flutter/material.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/models/chat/chat_message.dart';
import 'package:pave/ui/chat/widgets/chat_recommendation_card.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/ui/shared/widgets/pave_typing_indicator.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// User message — right-aligned neon bubble with black text.
class UserBubble extends StatelessWidget {
  const UserBubble({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(maxWidth: context.screenWidth * 0.78),
        margin: EdgeInsets.only(
          left: context.spacing.xl,
          bottom: context.spacing.md,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: context.spacing.md,
          vertical: context.spacing.smd,
        ),
        decoration: BoxDecoration(
          color: ConstantColors.neonVolt,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(context.radii.card),
            topRight: Radius.circular(context.radii.card),
            bottomLeft: Radius.circular(context.radii.card),
            bottomRight: const Radius.circular(4),
          ),
        ),
        child: Text(
          text,
          style: context.textStyles.bodyMedium?.copyWith(
            color: ConstantColors.chBlack,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
      ),
    );
  }
}

/// Assistant message — left-aligned glass bubble with optional rich
/// recommendation cards, or a retry affordance on error.
class AssistantBubble extends StatelessWidget {
  const AssistantBubble({
    super.key,
    required this.message,
    required this.isSaved,
    required this.onTapBook,
    required this.onToggleSave,
    this.onRetry,
  });

  final ChatMessageModel message;
  final bool Function(String bookId) isSaved;
  final void Function(BookModel book) onTapBook;
  final void Function(BookModel book) onToggleSave;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final state = message.isError
        ? PaveAvatarState.error
        : (message.hasRecommendations
            ? PaveAvatarState.recommending
            : PaveAvatarState.happy);

    return Padding(
      padding: EdgeInsets.only(
        right: context.spacing.xl,
        bottom: context.spacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PaveAssistantAvatar(
            state: state,
            size: 34,
            showParticles: false,
            showGlow: false,
          ),
          SizedBox(width: context.spacing.sm),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PaveGlassCard(
                  gradient: context.gradients.aiReply,
                  padding: EdgeInsets.all(context.spacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        message.text,
                        style: context.textStyles.bodyMedium?.copyWith(
                          color: context.appColors.textPrimary,
                          height: 1.35,
                        ),
                      ),
                      if (message.isError && onRetry != null) ...[
                        SizedBox(height: context.spacing.sm),
                        PavePressable(
                          onTap: onRetry,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const PaveIcon(
                                PaveIconShape.retry,
                                size: 16,
                                active: true,
                              ),
                              SizedBox(width: context.spacing.xs),
                              Text(
                                'Retry',
                                style: context.textStyles.labelLarge?.copyWith(
                                  color: ConstantColors.neonVolt,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (message.hasRecommendations)
                  ...message.recommendations.map(
                    (rec) => Padding(
                      padding: EdgeInsets.only(top: context.spacing.sm),
                      child: ChatRecommendationCard(
                        rec: rec,
                        saved: isSaved(rec.book.id),
                        onTap: () => onTapBook(rec.book),
                        onToggleSave: () => onToggleSave(rec.book),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The "assistant is typing" row.
class AssistantTyping extends StatelessWidget {
  const AssistantTyping({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.spacing.md),
      child: Row(
        children: [
          const PaveAssistantAvatar(
            state: PaveAvatarState.thinking,
            size: 34,
            showParticles: false,
            showGlow: false,
          ),
          SizedBox(width: context.spacing.sm),
          PaveGlassCard(
            gradient: context.gradients.aiReply,
            padding: EdgeInsets.symmetric(
              horizontal: context.spacing.md,
              vertical: context.spacing.md,
            ),
            child: const PaveTypingIndicator(dotSize: 7),
          ),
        ],
      ),
    );
  }
}
