import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import 'package:pave/data/seed/seed_moods.dart';
import 'package:pave/ui/onboarding/bin/onboarding_bindings.dart';
import 'package:pave/ui/onboarding/controllers/onboarding_controller.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/ui/shared/widgets/pave_book_stack.dart';
import 'package:pave/ui/shared/widgets/pave_buttons.dart';
import 'package:pave/ui/shared/widgets/pave_chips.dart';
import 'package:pave/ui/shared/widgets/pave_surfaces.dart';
import 'package:pave/ui/shared/widgets/pave_text.dart';
import 'package:pave/ui/shared/widgets/pave_typing_indicator.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Animated 3-screen onboarding: step inside (book stack) → shaped around you →
/// ask anything (live chat demo). Token-only, dark, guest-first.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<OnboardingController>()) {
      OnboardingBindings().dependencies();
    }
    final c = Get.find<OnboardingController>();
    const bottomReserve = 132.0;

    return PaveGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            PageView(
              controller: c.pageController,
              onPageChanged: c.onPageChanged,
              children: const [
                _StartPage(bottomReserve: bottomReserve),
                _ShapedPage(bottomReserve: bottomReserve),
                _AskPage(bottomReserve: bottomReserve),
              ],
            ),
            Positioned(
              top: context.topSafeArea + context.spacing.sm,
              right: context.screenPadding,
              child: Obx(
                () => AnimatedOpacity(
                  opacity: c.isLast ? 0 : 1,
                  duration: context.motion.normal,
                  child: GestureDetector(
                    onTap: c.isLast ? null : c.skip,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.all(context.spacing.sm),
                      child: Text(
                        'Skip',
                        style: context.textStyles.labelLarge?.copyWith(
                          color: context.appColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: context.screenPadding,
              right: context.screenPadding,
              bottom: context.bottomSafeArea + context.spacing.md,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SmoothPageIndicator(
                    controller: c.pageController,
                    count: OnboardingController.pageCount,
                    effect: ExpandingDotsEffect(
                      dotHeight: 6,
                      dotWidth: 6,
                      expansionFactor: 4,
                      spacing: 6,
                      activeDotColor: ConstantColors.neonVolt,
                      dotColor: context.appColors.borderDefault,
                    ),
                  ),
                  SizedBox(height: context.spacing.lg),
                  Obx(
                    () => PaveButton.neon(
                      label: switch (c.page.value) {
                        0 => 'Get started',
                        OnboardingController.pageCount - 1 => 'Start reading',
                        _ => 'Next',
                      },
                      expand: true,
                      onTap: c.next,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.bottomReserve, required this.child});
  final double bottomReserve;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.screenPadding,
          context.spacing.xl,
          context.screenPadding,
          bottomReserve,
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [child],
            ),
          ),
        ),
      ),
    );
  }
}

class _StartPage extends StatelessWidget {
  const _StartPage({required this.bottomReserve});
  final double bottomReserve;

  @override
  Widget build(BuildContext context) {
    return _Page(
      bottomReserve: bottomReserve,
      child: Column(
        children: [
          const PaveBookStack(height: 290)
              .animate()
              .fadeIn(duration: 800.ms)
              .scale(
                begin: const Offset(0.85, 0.85),
                end: const Offset(1, 1),
                curve: Curves.easeOutBack,
              ),
          SizedBox(height: context.spacing.xxl),
          const PaveSectionLabel('Welcome to Pave')
              .animate(delay: 300.ms)
              .fadeIn()
              .slideY(begin: 0.3, end: 0),
          SizedBox(height: context.spacing.md),
          Text(
            'Step inside your\nnext great read',
            textAlign: TextAlign.center,
            style: context.textStyles.displayLarge?.copyWith(
              color: context.appColors.neutralWhite,
              height: 1.05,
            ),
          ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.3, end: 0),
          SizedBox(height: context.spacing.md),
          Text(
            'An AI companion that finds books for your mood, taste, and curiosity.',
            textAlign: TextAlign.center,
            style: context.textStyles.bodyLarge?.copyWith(
              color: context.appColors.textSecondary,
            ),
          ).animate(delay: 500.ms).fadeIn(),
        ],
      ),
    );
  }
}

class _ShapedPage extends StatelessWidget {
  const _ShapedPage({required this.bottomReserve});
  final double bottomReserve;

  @override
  Widget build(BuildContext context) {
    final moods = kSeedMoods.take(5).toList();
    return _Page(
      bottomReserve: bottomReserve,
      child: Column(
        children: [
          const PaveAssistantAvatar(
            state: PaveAvatarState.recommending,
            size: 124,
          ).animate().fadeIn(duration: 600.ms).scale(
                begin: const Offset(0.85, 0.85),
                end: const Offset(1, 1),
                curve: Curves.easeOutBack,
              ),
          SizedBox(height: context.spacing.xl),
          Text(
            'Shaped around you',
            textAlign: TextAlign.center,
            style: context.textStyles.displayLarge?.copyWith(
              color: context.appColors.neutralWhite,
            ),
          ).animate(delay: 250.ms).fadeIn().slideY(begin: 0.3, end: 0),
          SizedBox(height: context.spacing.md),
          Text(
            'Pave learns from your genres, moods, reading goals, and favorite authors.',
            textAlign: TextAlign.center,
            style: context.textStyles.bodyLarge?.copyWith(
              color: context.appColors.textSecondary,
            ),
          ).animate(delay: 350.ms).fadeIn(),
          SizedBox(height: context.spacing.xl),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: context.spacing.sm,
            runSpacing: context.spacing.sm,
            children: [
              for (var i = 0; i < moods.length; i++)
                PaveMoodChip(
                  label: moods[i].label,
                  seed: moods[i].seed,
                  selected: i == 0 || i == 2,
                )
                    .animate(delay: (450 + i * 90).ms)
                    .fadeIn()
                    .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
            ],
          ),
          SizedBox(height: context.spacing.lg),
          PaveGlassCard(
            gradient: context.gradients.aiReply,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Facet('Genres'),
                _Facet('Moods'),
                _Facet('Goals'),
                _Facet('Authors'),
              ],
            ),
          ).animate(delay: 700.ms).fadeIn().slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }
}

class _Facet extends StatelessWidget {
  const _Facet(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 6,
          height: 6,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: ConstantColors.neonVolt,
              shape: BoxShape.circle,
            ),
          ),
        ),
        SizedBox(height: context.spacing.sm),
        Text(
          label,
          style: context.textStyles.labelMedium?.copyWith(
            color: context.appColors.textPrimary,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}

class _AskPage extends StatelessWidget {
  const _AskPage({required this.bottomReserve});
  final double bottomReserve;

  @override
  Widget build(BuildContext context) {
    return _Page(
      bottomReserve: bottomReserve,
      child: Column(
        children: [
          const PaveAssistantAvatar(
            state: PaveAvatarState.happy,
            size: 96,
          ).animate().fadeIn(duration: 600.ms),
          SizedBox(height: context.spacing.xl),
          Text(
            'Ask for any kind of book',
            textAlign: TextAlign.center,
            style: context.textStyles.displayLarge?.copyWith(
              color: context.appColors.neutralWhite,
            ),
          ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.3, end: 0),
          SizedBox(height: context.spacing.md),
          Text(
            'Chat naturally for cozy fiction, dark fantasy, a short book on discipline, or anything else.',
            textAlign: TextAlign.center,
            style: context.textStyles.bodyLarge?.copyWith(
              color: context.appColors.textSecondary,
            ),
          ).animate(delay: 300.ms).fadeIn(),
          SizedBox(height: context.spacing.xl),
          const _AskDemo().animate(delay: 450.ms).fadeIn().slideY(begin: 0.12, end: 0),
        ],
      ),
    );
  }
}

/// Self-playing chat demo: a query types itself into the composer, then the
/// assistant replies above it. Clean, fixed-height, magical.
class _AskDemo extends StatefulWidget {
  const _AskDemo();

  @override
  State<_AskDemo> createState() => _AskDemoState();
}

class _AskDemoState extends State<_AskDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 7000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _c.stop();
      _c.value = 1;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  static const _query = 'Find me a cozy fiction book';
  static const _reply = 'Try Legends & Lattes. Cozy, low stakes, and warm.';

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value;
        final qFrac = (t / 0.34).clamp(0.0, 1.0);
        final qText = _query.substring(0, (qFrac * _query.length).round());
        final aiTyping = t > 0.42 && t <= 0.62;
        final replyFrac = ((t - 0.62) / 0.30).clamp(0.0, 1.0);
        final rText = t > 0.62
            ? _reply.substring(0, (replyFrac * _reply.length).round())
            : '';
        final cursorOn = (t * 18).floor().isEven;

        return Column(
          children: [
            // Reply area (fixed height to avoid layout jump)
            SizedBox(
              height: 96,
              child: (aiTyping || rText.isNotEmpty)
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: PaveGlassCard(
                        glow: true,
                        gradient: context.gradients.aiReply,
                        padding: EdgeInsets.all(context.spacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const PaveAssistantAvatar(
                              state: PaveAvatarState.recommending,
                              size: 34,
                              showParticles: false,
                              showGlow: false,
                            ),
                            SizedBox(width: context.spacing.sm),
                            Expanded(
                              child: aiTyping
                                  ? const Align(
                                      alignment: Alignment.centerLeft,
                                      child: PaveTypingIndicator(dotSize: 7),
                                    )
                                  : Text(
                                      rText,
                                      style: context.textStyles.bodyMedium
                                          ?.copyWith(
                                        color: context.appColors.textPrimary,
                                        height: 1.3,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            SizedBox(height: context.spacing.md),
            // Composer
            Container(
              padding: EdgeInsets.fromLTRB(
                context.spacing.md,
                context.spacing.smd,
                context.spacing.xs,
                context.spacing.smd,
              ),
              decoration: BoxDecoration(
                color: context.appColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(context.radii.full),
                border: Border.all(
                  color: qText.isEmpty
                      ? context.appColors.borderDefault
                      : ConstantColors.neonVolt.withValues(alpha: 0.6),
                  width: context.borders.thin,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      qText.isEmpty ? 'Ask Pave anything…' : '$qText${cursorOn ? '▏' : ' '}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.bodyMedium?.copyWith(
                        color: qText.isEmpty
                            ? context.appColors.textMuted
                            : context.appColors.textPrimary,
                      ),
                    ),
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: ConstantColors.neonVolt,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: PaveIcon(
                        PaveIconShape.send,
                        size: 17,
                        color: ConstantColors.chBlack,
                        style: PaveIconStyle.circuit,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
