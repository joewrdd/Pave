import 'package:flutter/material.dart';

import 'package:pave/common/media/smart_image.dart';
import 'package:pave/utils/theme/extensions/extensions.dart';

/// Top-bar avatar — circular, tappable, with subtle drop shadow.
class TopBarAvatar extends StatelessWidget {
  const TopBarAvatar({
    super.key,
    this.imageUrl,
    this.placeholder,
    this.onTap,
    this.size,
  });

  final String? imageUrl;
  final Widget? placeholder;
  final VoidCallback? onTap;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final avatarSize = size ?? context.appTheme.layouts.topBarAvatarSize;
    final body = Container(
      width: avatarSize,
      height: avatarSize,
      decoration: BoxDecoration(
        color: context.appColors.surfaceContainer,
        shape: BoxShape.circle,
        boxShadow: context.shadows.avatar,
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null
          ? SmartImage(url: imageUrl!, fit: BoxFit.cover)
          : (placeholder ??
              Icon(
                Icons.person_outline,
                color: context.appColors.iconMuted,
                size: avatarSize * 0.6,
              )),
    );
    return GestureDetector(onTap: onTap, child: body);
  }
}
