import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';

import 'package:pave/data/shared/session/user_session_manager.dart';
import 'package:pave/ui/shared/widgets/pave_assistant_avatar.dart';
import 'package:pave/utils/theme/extensions/extensions.dart';

/// Splash screen with logo animation + waits for [UserSessionManager.pendingNavigation].
///
/// Both must complete before navigating away:
///   1. The 1.8-second logo animation (visual polish).
///   2. The async auth check ([UserSessionManager._checkInitialLoginState]).
///
/// If the auth check takes longer than animation + 2s, a pulsing 3-dot
/// indicator appears so the user knows something is happening.
class SplashRouterScreen extends StatefulWidget {
  const SplashRouterScreen({super.key});

  @override
  State<SplashRouterScreen> createState() => _SplashRouterScreenState();
}

class _SplashRouterScreenState extends State<SplashRouterScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _bounceScale;

  bool _animationComplete = false;
  bool _hasNavigated = false;
  Worker? _navWorker;
  bool _showLoadingPulse = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _bounceScale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.03), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.03, end: 1.0), weight: 50),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.556, 0.778, curve: Curves.easeInOut),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _animationComplete = true;
        _maybeNavigate();
        Future<void>.delayed(const Duration(seconds: 2), () {
          if (mounted && !_hasNavigated) {
            setState(() => _showLoadingPulse = true);
          }
        });
      }
    });

    SchedulerBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
      Future<void>.delayed(const Duration(milliseconds: 400), () {
        if (mounted) _controller.forward();
      });
    });

    final sessionManager = Get.find<UserSessionManager>();
    _navWorker = ever(sessionManager.pendingNavigation, (_) {
      _maybeNavigate();
    });
  }

  void _maybeNavigate() {
    if (_hasNavigated || !_animationComplete) return;
    final nav = Get.find<UserSessionManager>().pendingNavigation.value;
    if (nav == null) return;
    _hasNavigated = true;

    switch (nav) {
      case NavNamed(:final route, :final arguments):
        Get.offAllNamed<dynamic>(route, arguments: arguments);
      case NavWidget(:final builder, :final binding):
        Get.offAll<dynamic>(builder, binding: binding);
    }
  }

  @override
  void dispose() {
    _navWorker?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Transform.scale(
              scale: _bounceScale.value,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PaveAssistantAvatar(
                    state: PaveAvatarState.idle,
                    size: 132,
                  ),
                  SizedBox(height: context.spacing.lg),
                  Text(
                    'PAVE',
                    style: context.textStyles.displayLarge?.copyWith(
                      color: context.appColors.neutralWhite,
                      letterSpacing: 2,
                    ),
                  ),
                  if (_showLoadingPulse)
                    Padding(
                      padding: EdgeInsets.only(top: context.spacing.xl),
                      child: _LoadingPulse(color: context.appColors.textPrimary),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LoadingPulse extends StatefulWidget {
  const _LoadingPulse({required this.color});

  final Color color;

  @override
  State<_LoadingPulse> createState() => _LoadingPulseState();
}

class _LoadingPulseState extends State<_LoadingPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.3, end: 1.0).animate(
        CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: context.opacity.scrim),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
