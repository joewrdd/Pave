import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:oktoast/oktoast.dart';

import 'package:pave/data/shared/session/user_session_manager.dart';
import 'package:pave/ui/profile/screens/account_screen.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_back_button.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Settings — account & app preferences. A group of primary cards (Edit
/// profile, Language, …) plus an "Other" list (legal + logout).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _soon() => showToast('Coming soon');

  @override
  Widget build(BuildContext context) {
    final gutter = context.screenPadding;
    return PaveGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _TopBar(),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    context.spacing.md,
                    gutter,
                    context.bottomSafeArea + context.spacing.xl,
                  ),
                  children: [
                    _SettingsCard(
                      icon: LucideIcons.squarePen,
                      label: 'Edit profile',
                      onTap: () => Get.to<void>(() => const AccountScreen()),
                    ),
                    _gap(context),
                    _SettingsCard(
                      icon: LucideIcons.globe,
                      label: 'Language',
                      onTap: _soon,
                    ),
                    _gap(context),
                    _SettingsCard(
                      icon: LucideIcons.bell,
                      label: 'Notifications',
                      onTap: _soon,
                    ),
                    _gap(context),
                    _SettingsCard(
                      icon: LucideIcons.shield,
                      label: 'Privacy',
                      onTap: _soon,
                    ),
                    _gap(context),
                    _SettingsCard(
                      icon: LucideIcons.mail,
                      label: 'Contact us',
                      onTap: _soon,
                    ),
                    _gap(context),
                    _SettingsCard(
                      icon: LucideIcons.settings,
                      label: 'Consent',
                      onTap: _soon,
                    ),
                    SizedBox(height: context.spacing.xl),
                    Text(
                      'Other',
                      style: context.textStyles.titleMedium?.copyWith(
                        color: context.appColors.neutralWhite,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: context.spacing.sm),
                    _OtherRow(label: 'Terms and conditions', onTap: _soon),
                    _OtherRow(label: 'Privacy policy', onTap: _soon),
                    _OtherRow(
                      label: 'Logout',
                      destructive: true,
                      onTap: () async {
                        await Get.find<UserSessionManager>().logout();
                        Get.back<void>();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gap(BuildContext context) => SizedBox(height: context.spacing.md);
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.screenPadding,
        vertical: context.spacing.sm,
      ),
      child: Row(
        children: [
          const PaveBackButton(),
          Expanded(
            child: Center(
              child: Text(
                'Settings',
                style: context.textStyles.titleLarge?.copyWith(
                  color: context.appColors.neutralWhite,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 42),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PaveGlassCard(
      onTap: onTap,
      radius: context.radii.lg,
      padding: EdgeInsets.symmetric(
        horizontal: context.spacing.md,
        vertical: context.spacing.md,
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: context.appColors.iconSecondary),
          SizedBox(width: context.spacing.md),
          Text(
            label,
            style: context.textStyles.bodySmall?.copyWith(
              color: context.appColors.neutralWhite,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _OtherRow extends StatelessWidget {
  const _OtherRow({
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color =
        destructive ? context.colors.error : context.appColors.textSecondary;
    return PavePressable(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: context.spacing.md),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: context.textStyles.bodySmall?.copyWith(
                  color: color,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            PaveIcon(
              PaveIconShape.chevronRight,
              size: 18,
              color:
                  destructive
                      ? context.colors.error
                      : context.appColors.iconMuted,
            ),
          ],
        ),
      ),
    );
  }
}
