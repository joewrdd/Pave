import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/tokens/app_gradients.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// A one-shot neon + white confetti burst for reward moments (first save,
/// finishing onboarding, reaching a reader tier). Self-contained: it inserts a
/// transient overlay, plays once, and cleans itself up. Honors reduce-motion.
abstract final class PaveConfetti {
  static void burst() {
    final context = Get.overlayContext;
    if (context == null || context.reduceMotion) return;

    final controller =
        ConfettiController(duration: const Duration(milliseconds: 500));
    final overlay = Overlay.of(context);
    late final OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: Align(
          alignment: const Alignment(0, -0.2),
          child: ConfettiWidget(
            confettiController: controller,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            numberOfParticles: 22,
            maxBlastForce: 26,
            minBlastForce: 10,
            gravity: 0.28,
            emissionFrequency: 0.06,
            minimumSize: const Size(6, 6),
            maximumSize: const Size(12, 12),
            colors: const [
              ConstantColors.neonVolt,
              Colors.white,
              AppGradients.bloomLime,
            ],
          ),
        ),
      ),
    );

    overlay.insert(entry);
    controller.play();
    // Let particles finish falling, then tear down.
    Future<void>.delayed(const Duration(milliseconds: 2600), () {
      controller.dispose();
      entry.remove();
    });
  }
}
