import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:pave/data/repositories/profile/local_profile_repository.dart';
import 'package:pave/data/shared/session/user_session_manager.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/ui/shared/widgets/pave_text.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Account & personal settings — edit the local display name and avatar accent,
/// view the signed-in identity, and sign out. Name/avatar are stored on-device
/// (Pave has no user backend); email is the account identity and read-only.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _repo = Get.find<LocalProfileRepository>();
  final _session = Get.find<UserSessionManager>();
  late final TextEditingController _name;
  int? _accent;

  static const List<int> _accents = [
    0xFFFAFF69, // neon volt
    0xFFB6FF3C, // lime
    0xFF19E3B1, // teal
    0xFF38E1FF, // cyan
    0xFF8B5CF6, // violet
    0xFFE879F9, // magenta
    0xFFFFB347, // amber
    0xFF8AB0FF, // periwinkle
  ];

  @override
  void initState() {
    super.initState();
    final p = _repo.get();
    _name = TextEditingController(
      text: p.displayName ?? _session.currentUser?.name ?? '',
    );
    _accent = p.accentColor;
  }

  @override
  void dispose() {
    _persistName();
    _name.dispose();
    super.dispose();
  }

  void _persistName() {
    final text = _name.text.trim();
    _repo.update(
      (c) => c.copyWith(displayName: text, clearName: text.isEmpty),
    );
  }

  void _selectAccent(int argb) {
    HapticFeedback.selectionClick();
    setState(() => _accent = _accent == argb ? null : argb);
    _repo.update(
      (c) => c.copyWith(accentColor: argb, clearAccent: _accent == null),
    );
  }

  Future<void> _signOut() async {
    HapticFeedback.lightImpact();
    await _session.logout();
    Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final gutter = context.screenPadding;
    final accent =
        _accent != null ? Color(_accent!) : ConstantColors.neonVolt;
    final email = _session.currentUser?.email;

    return PaveGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TopBar(onBack: () => Get.back<void>()),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    context.spacing.md,
                    gutter,
                    context.bottomSafeArea + context.spacing.xxl,
                  ),
                  children: [
                    Center(child: _AvatarPreview(accent: accent, name: _name.text)),
                    SizedBox(height: context.spacing.xl),
                    const PaveSectionLabel('Display name'),
                    SizedBox(height: context.spacing.sm),
                    _NameField(controller: _name, accent: accent),
                    SizedBox(height: context.spacing.xl),
                    const PaveSectionLabel('Avatar color'),
                    SizedBox(height: context.spacing.md),
                    Wrap(
                      spacing: context.spacing.md,
                      runSpacing: context.spacing.md,
                      children: [
                        for (final a in _accents)
                          _Swatch(
                            argb: a,
                            selected: _accent == a,
                            onTap: () => _selectAccent(a),
                          ),
                      ],
                    ),
                    SizedBox(height: context.spacing.xl),
                    const PaveSectionLabel('Account'),
                    SizedBox(height: context.spacing.sm),
                    _InfoRow(
                      shape: PaveIconShape.profile,
                      label: 'Signed in',
                      value: email ?? '—',
                    ),
                    SizedBox(height: context.spacing.lg),
                    const _LocalNote(),
                    SizedBox(height: context.spacing.xl),
                    _SignOutButton(onTap: _signOut),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.screenPadding,
        vertical: context.spacing.sm,
      ),
      child: Row(
        children: [
          PavePressable(
            onTap: onBack,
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
              child: Center(
                child: Transform.rotate(
                  angle: 3.14159,
                  child: const PaveIcon(PaveIconShape.chevronRight, size: 20),
                ),
              ),
            ),
          ),
          SizedBox(width: context.spacing.md),
          Text(
            'Account',
            style: context.textStyles.titleLarge?.copyWith(
              color: context.appColors.neutralWhite,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarPreview extends StatelessWidget {
  const _AvatarPreview({required this.accent, required this.name});
  final Color accent;
  final String name;

  @override
  Widget build(BuildContext context) {
    final letter = name.trim().isEmpty ? 'R' : name.trim()[0].toUpperCase();
    return Container(
      width: 96,
      height: 96,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: accent.withValues(alpha: 0.16),
        border: Border.all(color: accent, width: 1.5),
        boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.35), blurRadius: 24)],
      ),
      child: Text(
        letter,
        style: context.textStyles.displaySmall?.copyWith(
          color: accent,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField({required this.controller, required this.accent});
  final TextEditingController controller;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      cursorColor: accent,
      style: context.textStyles.bodyLarge?.copyWith(
        color: context.appColors.neutralWhite,
      ),
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        hintText: 'Your name',
        hintStyle: context.textStyles.bodyLarge?.copyWith(
          color: context.appColors.textMuted,
        ),
        filled: true,
        fillColor: context.appColors.surfaceSubtle,
        contentPadding: EdgeInsets.symmetric(
          horizontal: context.spacing.md,
          vertical: context.spacing.mds,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(context.radii.input),
          borderSide: BorderSide(
            color: context.appColors.borderDefault,
            width: context.borders.thin,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(context.radii.input),
          borderSide: BorderSide(color: accent, width: context.borders.thin),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.argb,
    required this.selected,
    required this.onTap,
  });
  final int argb;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(argb);
    return PavePressable(
      onTap: onTap,
      scale: 0.9,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color.withValues(alpha: selected ? 1 : 0.85),
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? context.appColors.neutralWhite : Colors.transparent,
            width: 2,
          ),
          boxShadow: selected
              ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 16)]
              : null,
        ),
        child: selected
            ? const Icon(Icons.check, size: 18, color: ConstantColors.chBlack)
            : null,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.shape,
    required this.label,
    required this.value,
  });
  final PaveIconShape shape;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return PaveGlassCard(
      padding: EdgeInsets.all(context.spacing.md),
      child: Row(
        children: [
          PaveIcon(shape, size: 18, color: context.appColors.iconSecondary),
          SizedBox(width: context.spacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: context.appColors.textMuted,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: context.appColors.neutralWhite,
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

class _LocalNote extends StatelessWidget {
  const _LocalNote();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PaveIcon(PaveIconShape.saved, size: 16),
        SizedBox(width: context.spacing.sm),
        Expanded(
          child: Text(
            'Your name and avatar are saved on this device only and never leave it.',
            style: context.textStyles.bodySmall?.copyWith(
              color: context.appColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}

class _SignOutButton extends StatelessWidget {
  const _SignOutButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PavePressable(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: context.spacing.mds),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.radii.button),
          border: Border.all(
            color: context.colors.error.withValues(alpha: 0.5),
            width: context.borders.thin,
          ),
        ),
        child: Text(
          'Sign out',
          style: context.textStyles.labelLarge?.copyWith(
            color: context.colors.error,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
