import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// The app's circular glass back button — a flipped chevron in a charcoal-ringed
/// glass disc. Defaults to [Get.back].
class PaveBackButton extends StatelessWidget {
  const PaveBackButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PavePressable(
      onTap: onTap ?? () => Get.back<void>(),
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
    );
  }
}
