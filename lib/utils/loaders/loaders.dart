import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:oktoast/oktoast.dart' as ok;

import '../constants/colors.dart';
import '../theme/extensions/extensions.dart';

/// Snackbar pill UI for success / warning / error / undo / rate-limited toasts.
///
/// **§5 cleanup vs open_eats:**
///   - Removed `addedToCartSnackBar` (duplicate of `successSnackBar`).
///   - Removed dependency on hardcoded `ConstantColors.snackbar*` names.
///     Borders now derived via `Color.lerp` to white (auto-tinted).
class Loaders {
  Loaders._();

  static BuildContext? get _ctx => Get.context;
  static bool _rateLimitedShowing = false;

  static void hideSnackBar() {
    final c = _ctx;
    if (c == null) return;
    ScaffoldMessenger.of(c).hideCurrentSnackBar();
  }

  static Color _border(Color base) =>
      Color.lerp(base, const Color(0xFFFFFFFF), 0.3)!;

  // =========================================================================
  // CORE PILL BUILDER
  // =========================================================================

  static void _showPill({
    required String message,
    required Color bg,
    required Color border,
    required IconData icon,
    int duration = 3,
    VoidCallback? onUndo,
  }) {
    final ctx = _ctx;
    if (ctx == null) {
      if (kDebugMode) debugPrint('[Loaders] No context — falling back to toast');
      ok.showToast(
        message,
        position: ok.ToastPosition.center,
        duration: const Duration(seconds: 2),
      );
      return;
    }

    final pillTextStyle = ctx.textStyles.labelMedium?.copyWith(
      color: ConstantColors.textOnPrimary,
      fontWeight: FontWeight.w500,
    );
    final undoTextStyle = pillTextStyle?.copyWith(
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationColor: ConstantColors.textOnPrimary,
    );

    Get.snackbar(
      '',
      '',
      snackPosition: SnackPosition.TOP,
      duration: Duration(seconds: duration),
      isDismissible: true,
      backgroundColor: Colors.transparent,
      padding: EdgeInsets.zero,
      margin: EdgeInsets.only(top: ctx.spacing.md),
      borderRadius: 0,
      barBlur: 0,
      boxShadows: const [],
      titleText: const SizedBox.shrink(),
      messageText: Center(
        child: Container(
          constraints: BoxConstraints(
            minHeight: ctx.componentSizes.buttonHeightSm,
            maxWidth: Get.width - ctx.spacing.xl,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: ctx.spacing.base,
            vertical: ctx.spacing.mds,
          ),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(ctx.radii.full),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: ctx.iconSizes.sm,
                height: ctx.iconSizes.sm,
                decoration: BoxDecoration(
                  color: ConstantColors.textOnPrimary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(icon, size: ctx.iconSizes.xxs, color: bg),
                ),
              ),
              SizedBox(width: ctx.spacing.xs),
              Flexible(
                child: Text(
                  message,
                  maxLines: onUndo != null ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  style: pillTextStyle,
                ),
              ),
              if (onUndo != null) ...[
                Container(
                  height: ctx.spacing.smd,
                  width: ctx.borders.thin,
                  margin: EdgeInsets.symmetric(horizontal: ctx.spacing.sm),
                  color: ConstantColors.textOnPrimary
                      .withValues(alpha: ctx.opacity.scrim),
                ),
                GestureDetector(
                  onTap: () {
                    onUndo();
                    Get.closeCurrentSnackbar();
                  },
                  child: Text('Undo', style: undoTextStyle),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // PUBLIC API
  // =========================================================================

  static void successSnackBar({required String message, int duration = 3}) {
    _showPill(
      message: message,
      bg: ConstantColors.success,
      border: _border(ConstantColors.success),
      icon: LucideIcons.check,
      duration: duration,
    );
  }

  static void warningSnackBar({required String message, int duration = 3}) {
    _showPill(
      message: message,
      bg: ConstantColors.warning,
      border: _border(ConstantColors.warning),
      icon: LucideIcons.triangleAlert,
      duration: duration,
    );
  }

  static void errorSnackBar({required String message, int duration = 3}) {
    _showPill(
      message: message,
      bg: ConstantColors.error,
      border: _border(ConstantColors.error),
      icon: LucideIcons.x,
      duration: duration,
    );
  }

  static void undoSnackBar({
    required String message,
    required VoidCallback onUndo,
    int duration = 4,
  }) {
    _showPill(
      message: message,
      bg: ConstantColors.error,
      border: _border(ConstantColors.error),
      icon: LucideIcons.trash2,
      duration: duration,
      onUndo: onUndo,
    );
  }

  static void validationSnackBar({
    required List<String> errors,
    String? message,
    int duration = 3,
  }) {
    if (message == null && errors.isEmpty) return;
    _showPill(
      message: message ?? errors.join(', '),
      bg: ConstantColors.error,
      border: _border(ConstantColors.error),
      icon: LucideIcons.circleAlert,
      duration: duration,
    );
  }

  static void rateLimitedSnackBar({Duration? retryAfter}) {
    if (_rateLimitedShowing) return;

    if (retryAfter == null || retryAfter.inSeconds <= 0) {
      warningSnackBar(message: 'Too many requests. Please try again later.');
      return;
    }

    final ctx = _ctx;
    if (ctx == null) {
      ok.showToast(
        'Too many requests. Try again in ${retryAfter.inSeconds}s',
        position: ok.ToastPosition.center,
        duration: const Duration(seconds: 2),
      );
      return;
    }

    _rateLimitedShowing = true;

    Get.snackbar(
      '',
      '',
      snackPosition: SnackPosition.TOP,
      duration: retryAfter,
      isDismissible: true,
      backgroundColor: Colors.transparent,
      padding: EdgeInsets.zero,
      margin: EdgeInsets.only(top: ctx.spacing.md),
      borderRadius: 0,
      barBlur: 0,
      boxShadows: const [],
      titleText: const SizedBox.shrink(),
      messageText: _RateLimitedSnackbarBody(initial: retryAfter),
    );
  }
}

class _RateLimitedSnackbarBody extends StatefulWidget {
  const _RateLimitedSnackbarBody({required this.initial});

  final Duration initial;

  @override
  State<_RateLimitedSnackbarBody> createState() =>
      _RateLimitedSnackbarBodyState();
}

class _RateLimitedSnackbarBodyState extends State<_RateLimitedSnackbarBody> {
  late int _secondsLeft;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.initial.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _secondsLeft = (_secondsLeft - 1).clamp(0, 999));
      if (_secondsLeft <= 0) {
        t.cancel();
        Get.closeCurrentSnackbar();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    Loaders._rateLimitedShowing = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pillTextStyle = context.textStyles.labelMedium?.copyWith(
      color: ConstantColors.textOnPrimary,
      fontWeight: FontWeight.w500,
    );
    final border = Loaders._border(ConstantColors.warning);
    return Center(
      child: Container(
        constraints: BoxConstraints(
          minHeight: context.componentSizes.buttonHeightSm,
          maxWidth: Get.width - context.spacing.xl,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: context.spacing.base,
          vertical: context.spacing.mds,
        ),
        decoration: BoxDecoration(
          color: ConstantColors.warning,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(context.radii.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: context.iconSizes.sm,
              height: context.iconSizes.sm,
              decoration: BoxDecoration(
                color: ConstantColors.textOnPrimary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  LucideIcons.timer,
                  size: context.iconSizes.xxs,
                  color: ConstantColors.warning,
                ),
              ),
            ),
            SizedBox(width: context.spacing.xs),
            Flexible(
              child: Text(
                'Too many requests. Try again in ${_secondsLeft}s',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                softWrap: true,
                style: pillTextStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// `dart:ui` imported only for `lerpDouble` in some platforms — kept for future.
// ignore: unused_element
double? _placeholder() => lerpDouble(0, 0, 0);
