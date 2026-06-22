import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Small "verified" check badge — for trusted accounts / providers.
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.size, this.color});

  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      LucideIcons.badgeCheck,
      size: size ?? context.iconSizes.sm,
      color: color ?? context.appColors.blue600,
    );
  }
}
