import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:pave/common/inputs/phone_number_field.dart';
import 'package:pave/common/inputs/verification_code_field.dart';
import 'package:pave/ui/auth/bin/verify_bindings.dart';
import 'package:pave/ui/auth/controllers/verify_controller.dart';
import 'package:pave/ui/shared/widgets/pave_back_button.dart';
import 'package:pave/ui/shared/widgets/pave_buttons.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Email / phone OTP sign-in — re-skinned to the Pave aesthetic (black canvas,
/// glass back button, neon CTAs).
class VerifyScreen extends StatelessWidget {
  const VerifyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<VerifyController>()) {
      VerifyBindings().dependencies();
    }
    final controller = Get.find<VerifyController>();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final gutter = context.screenPadding;

    return PaveGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  context.spacing.sm,
                  gutter,
                  0,
                ),
                child: const PaveBackButton(),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: Obx(() {
                    switch (controller.step.value) {
                      case VerifyStep.email:
                        return _StepColumn(
                          title: 'Enter your email',
                          subtitle: 'Sign in or sign up with your email.',
                          body: _PaveField(
                            controller: emailController,
                            hint: 'you@example.com',
                            keyboardType: TextInputType.emailAddress,
                            onChanged: (v) => controller.email.value = v,
                          ),
                          cta: 'Continue',
                          onCta: () async {
                            if (controller.email.value.isEmpty) return;
                            await controller.sendEmailOtp();
                          },
                          isLoading: controller.isLoading,
                        );
                      case VerifyStep.emailOtp:
                        return _OtpStep(
                          subtitle:
                              'Enter the 6-digit code sent to ${controller.email.value}.',
                          controller: controller,
                          onVerify: controller.verifyEmailOtp,
                        );
                      case VerifyStep.phone:
                        return _StepColumn(
                          title: 'Add your phone number',
                          subtitle: "We'll send you a confirmation code.",
                          body: PhoneNumberField(
                            controller: phoneController,
                            onChanged: (v) => controller.phoneNumber.value = v,
                          ),
                          cta: 'Continue',
                          onCta: () async {
                            if (controller.phoneNumber.value.isEmpty) return;
                            await controller.sendPhoneOtp();
                          },
                          isLoading: controller.isLoading,
                        );
                      case VerifyStep.phoneOtp:
                        return _OtpStep(
                          subtitle:
                              'Enter the 6-digit code sent to ${controller.phoneNumber.value}.',
                          controller: controller,
                          onVerify: controller.verifyPhoneOtp,
                        );
                    }
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepColumn extends StatelessWidget {
  const _StepColumn({
    required this.title,
    required this.subtitle,
    required this.body,
    required this.cta,
    required this.onCta,
    required this.isLoading,
  });

  final String title;
  final String subtitle;
  final Widget body;
  final String cta;
  final VoidCallback onCta;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: context.spacing.xl),
        Text(
          title,
          style: context.textStyles.headlineMedium?.copyWith(
            color: context.appColors.neutralWhite,
          ),
        ),
        SizedBox(height: context.spacing.sm),
        Text(
          subtitle,
          style: context.textStyles.bodyMedium?.copyWith(
            color: context.appColors.textSecondary,
          ),
        ),
        SizedBox(height: context.spacing.xl),
        body,
        const Spacer(),
        PaveButton.neon(
          label: cta,
          expand: true,
          loading: isLoading,
          onTap: onCta,
        ),
        SizedBox(height: context.spacing.lg),
      ],
    );
  }
}

class _OtpStep extends StatelessWidget {
  const _OtpStep({
    required this.subtitle,
    required this.controller,
    required this.onVerify,
  });

  final String subtitle;
  final VerifyController controller;
  final Future<void> Function() onVerify;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: context.spacing.xl),
        Text(
          'Verification code',
          style: context.textStyles.headlineMedium?.copyWith(
            color: context.appColors.neutralWhite,
          ),
        ),
        SizedBox(height: context.spacing.sm),
        Text(
          subtitle,
          style: context.textStyles.bodyMedium?.copyWith(
            color: context.appColors.textSecondary,
          ),
        ),
        SizedBox(height: context.spacing.xl),
        VerificationCodeField(
          onChanged: (v) => controller.code.value = v,
          onCompleted: (_) async => onVerify(),
        ),
        SizedBox(height: context.spacing.md),
        Obx(
          () => PavePressable(
            onTap: controller.isResendReady ? controller.resendCurrentStep : null,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: context.spacing.sm),
              child: Text(
                controller.isResendReady
                    ? 'Resend code'
                    : 'Resend in ${controller.resendTimerText}',
                style: context.textStyles.labelLarge?.copyWith(
                  color: controller.isResendReady
                      ? ConstantColors.neonVolt
                      : context.appColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        Obx(
          () => PaveButton.neon(
            label: 'Verify',
            expand: true,
            loading: controller.isLoading,
            onTap: () async => onVerify(),
          ),
        ),
        SizedBox(height: context.spacing.lg),
      ],
    );
  }
}

/// A Pave-styled text field — dark fill, charcoal border, neon focus + cursor.
class _PaveField extends StatelessWidget {
  const _PaveField({
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: keyboardType,
      autofocus: true,
      cursorColor: ConstantColors.neonVolt,
      style: context.textStyles.bodyLarge?.copyWith(
        color: context.appColors.neutralWhite,
      ),
      decoration: InputDecoration(
        hintText: hint,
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
          borderSide: const BorderSide(
            color: ConstantColors.neonVolt,
            width: 1,
          ),
        ),
      ),
    );
  }
}
