import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/ui/shared/widgets/pave_book_card.dart';
import 'package:pave/ui/shared/widgets/pave_buttons.dart';
import 'package:pave/ui/shared/widgets/pave_chips.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/ui/shared/widgets/pave_text.dart';
import 'package:pave/ui/shared/widgets/pave_typing_indicator.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/tokens/app_gradients.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// **Dev-only** Phase 0 checkpoint gallery. Renders the re-skinned theme + every
/// shared primitive so the look (and the three icon style directions) can be
/// reviewed before product screens are built. Not shipped.
class PaveGalleryScreen extends StatelessWidget {
  const PaveGalleryScreen({super.key});

  static const _iconShapes = [
    PaveIconShape.home,
    PaveIconShape.discover,
    PaveIconShape.search,
    PaveIconShape.profile,
    PaveIconShape.save,
    PaveIconShape.send,
    PaveIconShape.aiMark,
    PaveIconShape.chat,
  ];

  @override
  Widget build(BuildContext context) {
    // This dev route bypasses SplashRouterScreen (which normally removes the
    // native splash), so clear it here or the white splash stays on top.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });
    final pad = context.screenPadding;
    return PaveGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: pad, vertical: pad),
            children: [
              _header(context),
              SizedBox(height: context.spacing.xl),
              _iconStyles(context),
              SizedBox(height: context.spacing.xl),
              _buttons(context),
              SizedBox(height: context.spacing.xl),
              _moods(context),
              SizedBox(height: context.spacing.xl),
              _prompts(context),
              SizedBox(height: context.spacing.xl),
              _assistantStates(context),
              SizedBox(height: context.spacing.xl),
              _books(context),
              SizedBox(height: context.spacing.xl),
              _glassTyping(context),
              SizedBox(height: context.spacing.xxl),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(
          child: PaveAssistantAvatar(
            state: PaveAvatarState.idle,
            size: 150,
          ),
        ),
        SizedBox(height: context.spacing.lg),
        Text(
          'PAVE',
          style: context.textStyles.displayLarge?.copyWith(
            color: context.appColors.neutralWhite,
            letterSpacing: 2,
          ),
        ),
        Text(
          'Find your next read.',
          style: context.textStyles.titleMedium?.copyWith(
            color: ConstantColors.neonVolt,
          ),
        ),
        SizedBox(height: context.spacing.lg),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            PaveStatNumber(value: '40M+', label: 'Books'),
            PaveStatNumber(
              value: '∞',
              label: 'Moods',
              accent: ConstantColors.neonVolt,
            ),
            PaveStatNumber(value: 'AI', label: 'Curated'),
          ],
        ),
      ],
    );
  }

  Widget _iconStyles(BuildContext context) {
    Widget row(String label, PaveIconStyle style) {
      return Padding(
        padding: EdgeInsets.only(bottom: context.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: context.textStyles.labelMedium?.copyWith(
                color: ConstantColors.neonVolt,
                letterSpacing: 1.0,
              ),
            ),
            SizedBox(height: context.spacing.sm),
            Wrap(
              spacing: context.spacing.lg,
              runSpacing: context.spacing.md,
              children: [
                for (final s in _iconShapes)
                  PaveIcon(s, size: 30, style: style),
              ],
            ),
          ],
        ),
      );
    }

    return _section(
      context,
      'Icons — pick a style',
      Column(
        children: [
          row('A · Circuit', PaveIconStyle.circuit),
          row('B · Duotone glow', PaveIconStyle.duotoneGlow),
          row('C · Constellation', PaveIconStyle.constellation),
        ],
      ),
    );
  }

  Widget _buttons(BuildContext context) {
    return _section(
      context,
      'Buttons',
      Wrap(
        spacing: context.spacing.md,
        runSpacing: context.spacing.md,
        children: [
          PaveButton.neon(label: 'Ask Pave', onTap: () {}),
          PaveButton.forest(label: 'Get started', onTap: () {}),
          PaveButton.ghost(label: 'Maybe later', onTap: () {}),
          PaveButton.neon(label: 'Loading', onTap: () {}, loading: true),
        ],
      ),
    );
  }

  Widget _moods(BuildContext context) {
    return _section(
      context,
      'Based on your mood',
      Wrap(
        spacing: context.spacing.sm,
        runSpacing: context.spacing.sm,
        children: [
          PaveMoodChip(
            label: 'Cozy',
            seed: const Color(0xFFFFB347),
            selected: true,
            onTap: () {},
          ),
          PaveMoodChip(
            label: 'Dark',
            seed: AppGradients.bloomViolet,
            onTap: () {},
          ),
          PaveMoodChip(
            label: 'Focus',
            seed: AppGradients.bloomLime,
            onTap: () {},
          ),
          PaveMoodChip(
            label: 'Calm',
            seed: AppGradients.bloomTeal,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _prompts(BuildContext context) {
    const prompts = [
      'Find me a dark fantasy book',
      'Something like Atomic Habits',
      'A cozy fiction under 300 pages',
    ];
    return _section(
      context,
      'Ask Pave',
      Wrap(
        spacing: context.spacing.sm,
        runSpacing: context.spacing.sm,
        children: [
          for (final p in prompts) PaveAiPromptChip(text: p, onTap: () {}),
        ],
      ),
    );
  }

  Widget _assistantStates(BuildContext context) {
    const states = PaveAvatarState.values;
    return _section(
      context,
      'Assistant states',
      Wrap(
        spacing: context.spacing.lg,
        runSpacing: context.spacing.md,
        children: [
          for (final s in states)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PaveAssistantAvatar(state: s, size: 74),
                SizedBox(height: context.spacing.xs),
                Text(
                  s.name,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: context.appColors.textSecondary,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _books(BuildContext context) {
    final books = [
      ('Legends & Lattes', 'Travis Baldree', true),
      ('The Black Company', 'Glen Cook', false),
      ('Deep Work', 'Cal Newport', false),
      ('Ninth House', 'Leigh Bardugo', false),
    ];
    return _section(
      context,
      "Today's AI picks",
      SizedBox(
        height: 300,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: books.length,
          separatorBuilder: (_, __) => SizedBox(width: context.spacing.md),
          itemBuilder: (_, i) {
            final (title, author, featured) = books[i];
            return PaveBookCard(
              title: title,
              author: author,
              featured: featured,
              saved: i == 0,
              onTap: () {},
              onToggleSave: () {},
            );
          },
        ),
      ),
    );
  }

  Widget _glassTyping(BuildContext context) {
    return _section(
      context,
      'Pave is thinking',
      PaveGlassCard(
        glow: true,
        gradient: context.gradients.aiReply,
        child: Row(
          children: [
            const PaveAssistantAvatar(
              state: PaveAvatarState.thinking,
              size: 56,
              showParticles: false,
            ),
            SizedBox(width: context.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Looking for the right book…',
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.appColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: context.spacing.sm),
                  const PaveTypingIndicator(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(BuildContext context, String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PaveSectionLabel(label, actionLabel: 'See all', onAction: () {}),
        SizedBox(height: context.spacing.md),
        child,
      ],
    );
  }
}
