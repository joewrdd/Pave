import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:pave/ui/profile/bin/profile_bindings.dart';
import 'package:pave/ui/profile/controllers/profile_controller.dart';
import 'package:pave/ui/profile/widgets/completion_meter.dart';
import 'package:pave/ui/profile/widgets/profile_taste.dart';
import 'package:pave/ui/profile/widgets/reader_dna_card.dart';
import 'package:pave/ui/profile/widgets/saved_strip.dart';
import 'package:pave/ui/profile/logic/reader_dna.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/ui/shared/widgets/pave_auth_prompt.dart';
import 'package:pave/ui/shared/widgets/pave_buttons.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/ui/shared/widgets/pave_text.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Profile — the reader's identity. Account-gated: a guest is invited to create
/// an account; a signed-in reader gets their evolving Reader DNA, archetype,
/// taste controls, shelf, and progression.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<ProfileController>()) {
      ProfileBindings().dependencies();
    }
    final c = Get.find<ProfileController>();
    return PaveGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Obx(() {
          c.version.value; // re-read derived state on any change
          return c.signedIn ? _ReaderProfile(c: c) : _GuestProfile(c: c);
        }),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────── Guest ──

class _GuestProfile extends StatelessWidget {
  const _GuestProfile({required this.c});
  final ProfileController c;

  @override
  Widget build(BuildContext context) {
    final gutter = context.screenPadding;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        gutter,
        context.topSafeArea + context.spacing.xl,
        gutter,
        context.bottomSafeArea + 110,
      ),
      children: [
        const Center(
          child: PaveAssistantAvatar(state: PaveAvatarState.curious, size: 120),
        ),
        SizedBox(height: context.spacing.xl),
        Text(
          'Pave doesn’t know you yet',
          textAlign: TextAlign.center,
          style: context.textStyles.headlineMedium?.copyWith(
            color: context.appColors.neutralWhite,
          ),
        ),
        SizedBox(height: context.spacing.sm),
        Text(
          'Create an account to build your reader identity. Save books, earn '
          'your one-of-a-kind Reader DNA, and a taste archetype that grows with '
          'you. Your library stays on your device.',
          textAlign: TextAlign.center,
          style: context.textStyles.bodySmall?.copyWith(
            color: context.appColors.textSecondary,
            height: 1.5,
            letterSpacing: -1,
          ),
        ),
        SizedBox(height: context.spacing.xl),
        ReaderDnaCard(
          dna: c.dna,
          resolve: 0.35,
          locked: true,
          savedCount: 0,
          savesRemaining: kDnaRevealThreshold,
          revealThreshold: kDnaRevealThreshold,
        ),
        SizedBox(height: context.spacing.xl),
        PaveButton.neon(
          label: 'Create your profile',
          expand: true,
          onTap:
              () => PaveAuthPrompt.show(
                title: 'Create your reader profile',
                message:
                    'Sign in to unlock saving, your Reader DNA, and a taste '
                    'archetype that grows with you. Everything stays on your device.',
              ),
        ),
        SizedBox(height: context.spacing.lg),
        const _Unlocks(),
      ],
    );
  }
}

class _Unlocks extends StatelessWidget {
  const _Unlocks();

  @override
  Widget build(BuildContext context) {
    Widget row(String label) => Padding(
      padding: EdgeInsets.only(top: context.spacing.sm),
      child: Row(
        children: [
          const PaveIcon(PaveIconShape.aiMark, size: 16, active: true),
          SizedBox(width: context.spacing.sm),
          Expanded(
            child: Text(
              label,
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PaveSectionLabel('What you’ll unlock'),
        row('A living Reader DNA, unique to your taste'),
        row('Your reading archetype, named by Pave'),
        row('A shelf of saved books, kept on this device'),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────── Reader ──

class _ReaderProfile extends StatelessWidget {
  const _ReaderProfile({required this.c});
  final ProfileController c;

  @override
  Widget build(BuildContext context) {
    final gutter = context.screenPadding;
    final dna = c.dna;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        gutter,
        context.topSafeArea + context.spacing.lg,
        gutter,
        context.bottomSafeArea + 110,
      ),
      children: [
        _AccountHeader(
          name: c.displayName,
          email: c.email,
          avatarUrl: c.avatarUrl,
          accent: c.accent,
          onSettings: c.openSettings,
        ),
        SizedBox(height: context.spacing.xl),
        Center(
          child: PaveAssistantAvatar(
            state: PaveAvatarState.happy,
            size: 92,
            mood: dna.isFormed ? dna.accent : null,
            showParticles: false,
          ),
        ),
        SizedBox(height: context.spacing.lg),
        ReaderDnaCard(
          dna: dna,
          resolve: c.dnaResolve,
          locked: c.dnaLocked,
          savedCount: c.savedCount,
          savesRemaining: c.dnaSavesRemaining,
          revealThreshold: kDnaRevealThreshold,
        ),
        SizedBox(height: context.spacing.lg),
        CompletionMeter(progress: c.progress),
        SizedBox(height: context.spacing.xl),
        ProfileTasteSection(
          genres: c.genres,
          selectedGenreIds: c.favoriteGenreIds,
          onToggleGenre: c.toggleGenre,
          moods: c.moods,
          selectedMoodIds: c.favoriteMoodIds,
          onToggleMood: c.toggleMood,
          intentions: ProfileController.intentions,
          selectedIntention: c.readingGoal,
          onSelectIntention: c.setIntention,
        ),
        SizedBox(height: context.spacing.xl),
        PaveSectionLabel('Your shelf · ${c.savedCount}'),
        SizedBox(height: context.spacing.md),
        SavedStrip(
          books: c.savedBooks,
          onTap: c.openBook,
          onBrowse: c.browseToSave,
        ),
      ],
    );
  }
}

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.accent,
    required this.onSettings,
  });

  final String name;
  final String? email;
  final String? avatarUrl;
  final Color accent;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Avatar(url: avatarUrl, name: name, accent: accent),
        SizedBox(width: context.spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PaveSectionLabel('Your profile'),
              SizedBox(height: context.spacing.xxs),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.headlineSmall?.copyWith(
                  color: context.appColors.neutralWhite,
                ),
              ),
              if (email != null)
                Text(
                  email!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: context.appColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(width: context.spacing.sm),
        // Only the gear is tappable → Settings.
        PavePressable(
          onTap: () {
            HapticFeedback.lightImpact();
            onSettings();
          },
          scale: 0.85,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: ConstantColors.glassDark,
              shape: BoxShape.circle,
              border: Border.all(
                color: context.appColors.borderDefault,
                width: context.borders.thin,
              ),
            ),
            child: Icon(
              LucideIcons.settings,
              size: 19,
              color: context.appColors.iconSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.url, required this.name, required this.accent});
  final String? url;
  final String name;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    const size = 56.0;
    if (url != null && url!.isNotEmpty) {
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: url!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) => _initial(context, size),
        ),
      );
    }
    return _initial(context, size);
  }

  Widget _initial(BuildContext context, double size) {
    final letter = name.trim().isEmpty ? 'R' : name.trim()[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: accent.withValues(alpha: 0.16),
        border: Border.all(color: accent, width: context.borders.thin),
      ),
      child: Text(
        letter,
        style: context.textStyles.titleLarge?.copyWith(
          color: accent,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
