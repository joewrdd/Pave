import 'package:flutter/material.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Standard horizontal divider — uses `borders.divider` width and
/// `borderMuted` color from the active theme.
class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.height, this.indent, this.endIndent});

  final double? height;
  final double? indent;
  final double? endIndent;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height ?? context.borders.divider,
      thickness: context.borders.divider,
      color: context.appColors.borderMuted,
      indent: indent ?? 0,
      endIndent: endIndent ?? 0,
    );
  }
}
