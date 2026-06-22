import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:pave/ui/auth/controllers/getting_started_controller.dart';
import 'package:pave/ui/shared/icons/brand_glyphs.dart';
import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/ui/shared/widgets/pave_back_button.dart';
import 'package:pave/ui/shared/widgets/pave_buttons.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';
import 'package:pave/utils/theme/extensions/tokens/app_gradients.dart';

/// Welcome — the first screen. Shows Pave's companion trio, then the account
/// CTAs. Reached as the entry screen (with "continue as guest") or pushed from
/// the guest gate (with a back button).
class GettingStartedScreen extends StatelessWidget {
  const GettingStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<GettingStartedController>()) {
      Get.put<GettingStartedController>(GettingStartedController());
    }
    final c = Get.find<GettingStartedController>();
    final gutter = context.screenPadding;
    final canGoBack = Navigator.of(context).canPop();

    return PaveGradientBackground(
      variant: PaveBackgroundVariant.hero,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Column(
              children: [
                SizedBox(height: context.spacing.sm),
                if (canGoBack)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: PaveBackButton(),
                  ),
                const Spacer(flex: 3),
                const _AvatarTrio(),
                SizedBox(height: context.spacing.xxl),
                Text(
                  'Welcome Back',
                  textAlign: TextAlign.center,

                  style: context.textStyles.displayLarge?.copyWith(
                    color: context.appColors.neutralWhite,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.underline,
                    decorationColor: ConstantColors.neonVolt,
                    decorationThickness: 0.5,
                    letterSpacing: -1,
                  ),
                ),
                SizedBox(height: context.spacing.sm),
                Text(
                  'PAVE',
                  textAlign: TextAlign.center,

                  style: context.textStyles.displayLarge?.copyWith(
                    color: context.appColors.neutralWhite,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.underline,
                    decorationColor: ConstantColors.neonVolt,
                    decorationThickness: 0.5,
                    letterSpacing: -1,
                  ),
                ),
                const Spacer(flex: 4),
                Obx(
                  () => _ProviderButton(
                    glyph: const AppleMark(
                      color: ConstantColors.neonVolt,
                      size: 22,
                    ),
                    label: 'Continue with Apple',
                    loading: c.userSession.isAppleLoading,
                    onTap: c.signInWithApple,
                  ),
                ),
                SizedBox(height: context.spacing.sm),
                Obx(
                  () => _ProviderButton(
                    glyph: const GoogleMark(
                      color: ConstantColors.neonVolt,
                      size: 22,
                    ),
                    label: 'Continue with Google',
                    loading: c.userSession.isGoogleLoading,
                    onTap: c.signInWithGoogle,
                  ),
                ),
                SizedBox(height: context.spacing.sm),
                PaveButton.neon(
                  label: 'Continue with email',
                  expand: true,
                  onTap: c.continueWithEmail,
                ),
                if (!canGoBack) ...[
                  SizedBox(height: context.spacing.md),
                  PavePressable(
                    onTap: c.continueAsGuest,
                    child: Padding(
                      padding: EdgeInsets.all(context.spacing.sm),
                      child: Text(
                        'Continue as guest',
                        style: context.textStyles.labelLarge?.copyWith(
                          color: context.appColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
                SizedBox(height: context.spacing.md),
                _Terms(),
                SizedBox(height: context.spacing.md),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Three companions, different expressions — the centre raised and tinted neon,
/// the wings tinted from the bloom palette.
class _AvatarTrio extends StatelessWidget {
  const _AvatarTrio();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Transform.translate(
            offset: const Offset(22, -4),
            child: const PaveAssistantAvatar(
              state: PaveAvatarState.curious,
              size: 74,
              mood: AppGradients.bloomTeal,
              showParticles: false,
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -30),
            child: const PaveAssistantAvatar(
              state: PaveAvatarState.excited,
              size: 108,
            ),
          ),
          Transform.translate(
            offset: const Offset(-22, -4),
            child: const PaveAssistantAvatar(
              state: PaveAvatarState.recommending,
              size: 74,
              mood: AppGradients.bloomViolet,
              showParticles: false,
            ),
          ),
        ],
      ),
    );
  }
}

/// Black CTA with our brand glyph + label in neon (Apple / Google).
class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.glyph,
    required this.label,
    required this.onTap,
    required this.loading,
  });

  final Widget glyph;
  final String label;
  final VoidCallback onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return PavePressable(
      enabled: !loading,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: context.spacing.mds),
        decoration: BoxDecoration(
          color: ConstantColors.chElevated,
          borderRadius: BorderRadius.circular(context.radii.button),
          border: Border.all(
            color: context.appColors.borderDefault,
            width: context.borders.thin,
          ),
        ),
        child:
            loading
                ? const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(
                        ConstantColors.neonVolt,
                      ),
                    ),
                  ),
                )
                : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    glyph,
                    SizedBox(width: context.spacing.smd),
                    Text(
                      label,
                      style: context.textStyles.labelLarge?.copyWith(
                        color: ConstantColors.neonVolt,
                        fontWeight: FontWeight.w700,
                        fontVariations: const [FontVariation('wght', 700)],
                      ),
                    ),
                  ],
                ),
      ),
    );
  }
}

class _Terms extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: context.textStyles.labelMedium?.copyWith(
          color: context.appColors.textPrimary,

          letterSpacing: -1,
        ),
        children: const [
          TextSpan(text: 'By continuing, you agree to our '),
          TextSpan(
            text: 'Terms of Use',
            style: TextStyle(decoration: TextDecoration.underline),
          ),
          TextSpan(text: ' and Privacy Policy.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
