import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/ui/chat/bin/chat_bindings.dart';
import 'package:pave/ui/chat/controllers/chat_controller.dart';
import 'package:pave/ui/chat/widgets/chat_bubbles.dart';
import 'package:pave/ui/chat/widgets/chat_composer.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/ui/shared/widgets/pave_chips.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/ui/shared/widgets/pave_scroll_blur.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// AI Chat — local mock-AI conversation with rich in-reply recommendations.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // The header floats over the conversation so older messages blur beneath it;
  // the composer stays pinned at the bottom. Header height is text-driven and
  // tier-scaled, so we measure it (token estimate for the first frame).
  final GlobalKey _headerKey = GlobalKey();
  double _headerHeight = 0;

  void _measureHeader() {
    final size = _headerKey.currentContext?.size;
    if (size == null) return;
    if ((size.height - _headerHeight).abs() > 0.5) {
      setState(() => _headerHeight = size.height);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ChatController>()) {
      ChatBindings().dependencies();
    }
    // Safety net for direct-route entry (idempotent) + header measurement.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
      _measureHeader();
    });
    final c = Get.find<ChatController>();
    final gutter = context.screenPadding;

    final headerBottom = _headerHeight > 0
        ? _headerHeight
        : context.topSafeArea + context.spacing.sm * 2 + 48;

    void toggleSave(BookModel b) {
      HapticFeedback.lightImpact();
      c.toggleSave(b);
    }

    return PaveGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Positioned.fill(
              child: Column(
                children: [
                  Expanded(
                    child: PaveScrollBlur(
                      controller: c.scrollController,
                      topBarBottom: headerBottom,
                      reverse: true,
                      child: Obx(() {
                        c.savedVersion.value; // re-render save icons on toggle
                        final msgs = c.messages;
                        final typing = c.isTyping.value;
                        if (msgs.isEmpty && !typing) {
                          return _empty(context, c, gutter, headerBottom);
                        }
                        final typingOffset = typing ? 1 : 0;
                        return ListView.builder(
                          controller: c.scrollController,
                          reverse: true,
                          padding: EdgeInsets.fromLTRB(
                            gutter,
                            headerBottom + context.spacing.md,
                            gutter,
                            context.spacing.md,
                          ),
                          itemCount: msgs.length + typingOffset,
                          itemBuilder: (_, i) {
                            if (typing && i == 0) {
                              return const AssistantTyping();
                            }
                            final idx = msgs.length - 1 - (i - typingOffset);
                            final m = msgs[idx];
                            if (m.isUser) return UserBubble(text: m.text);
                            return AssistantBubble(
                              message: m,
                              isSaved: c.isSaved,
                              onTapBook: c.openBookDetails,
                              onToggleSave: toggleSave,
                              onRetry: c.retryLastMessage,
                            );
                          },
                        );
                      }),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        gutter,
                        context.spacing.sm,
                        gutter,
                        context.spacing.sm,
                      ),
                      child: Obx(
                        () => ChatComposer(
                          controller: c.inputController,
                          active: c.draft.value.isNotEmpty,
                          canSend: c.canSend,
                          onSend: c.sendMessage,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _Header(key: _headerKey, c: c, gutter: gutter),
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty(
    BuildContext context,
    ChatController c,
    double gutter,
    double headerInset,
  ) {
    return ListView(
      padding: EdgeInsets.only(left: gutter, right: gutter, top: headerInset),
      children: [
        SizedBox(height: context.spacing.xl),
        const Center(
          child: PaveAssistantAvatar(state: PaveAvatarState.happy, size: 132),
        ),
        SizedBox(height: context.spacing.xl),
        Text(
          'Ask me for any kind of book',
          textAlign: TextAlign.center,
          style: context.textStyles.headlineSmall?.copyWith(
            color: context.appColors.neutralWhite,
          ),
        ),
        SizedBox(height: context.spacing.sm),
        Text(
          'Cozy fiction, dark fantasy, a short book on discipline, '
          'or something like a favorite.',
          textAlign: TextAlign.center,
          style: context.textStyles.bodyMedium?.copyWith(
            color: context.appColors.textSecondary,
          ),
        ),
        SizedBox(height: context.spacing.xl),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: context.spacing.sm,
          runSpacing: context.spacing.sm,
          children: [
            for (final p in ChatController.suggestedPrompts)
              PaveAiPromptChip(
                text: p,
                onTap: () => c.selectSuggestedPrompt(p),
              ),
          ],
        ),
      ],
    );
  }
}

/// Pinned chat header — back, the living avatar, "Ask Pave" title, and a clear
/// action. Floats above the conversation so older messages blur beneath it.
class _Header extends StatelessWidget {
  const _Header({super.key, required this.c, required this.gutter});
  final ChatController c;
  final double gutter;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: gutter,
          vertical: context.spacing.sm,
        ),
        child: Row(
          children: [
            _CircleIcon(
              shape: PaveIconShape.chevronRight,
              flip: true,
              onTap: () => Get.back<void>(),
            ),
            SizedBox(width: context.spacing.smd),
            Obx(
              () => PaveAssistantAvatar(
                state: c.assistantState.value,
                size: 38,
                showParticles: false,
                showGlow: false,
              ),
            ),
            SizedBox(width: context.spacing.mdd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ask Pave',
                    style: context.textStyles.titleMedium?.copyWith(
                      color: context.appColors.neutralWhite,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'AI reading companion',
                    style: context.textStyles.bodySmall?.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Obx(
              () => c.isEmpty
                  ? const SizedBox.shrink()
                  : _CircleIcon(
                      shape: PaveIconShape.close,
                      onTap: () {
                        HapticFeedback.lightImpact();
                        c.clearConversation();
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIcon extends StatelessWidget {
  const _CircleIcon({
    required this.shape,
    required this.onTap,
    this.flip = false,
  });

  final PaveIconShape shape;
  final VoidCallback onTap;
  final bool flip;

  @override
  Widget build(BuildContext context) {
    final icon = PaveIcon(
      shape,
      size: 18,
      color: context.appColors.iconPrimary,
    );
    return PavePressable(
      onTap: onTap,
      scale: 0.85,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: ConstantColors.glassDark,
          shape: BoxShape.circle,
          border: Border.all(
            color: context.appColors.borderDefault,
            width: context.borders.thin,
          ),
        ),
        child: Center(
          child: flip ? Transform.rotate(angle: 3.14159, child: icon) : icon,
        ),
      ),
    );
  }
}
