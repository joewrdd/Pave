import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Cached network image with optional shimmer placeholder.
///
/// **§5 fix vs open_eats:** shimmer baseColor / highlightColor are now
/// distinct (open_eats had both equal — shimmer never animated).
class AppCachedImage extends StatelessWidget {
  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.memCacheWidth,
    this.memCacheHeight,
    this.maxWidthDiskCache,
    this.maxHeightDiskCache,
    this.errorWidget,
    this.shimmer = false,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final int? maxWidthDiskCache;
  final int? maxHeightDiskCache;
  final Widget? errorWidget;
  final bool shimmer;

  @override
  Widget build(BuildContext context) {
    final image = CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: memCacheWidth,
      memCacheHeight: memCacheHeight,
      maxWidthDiskCache: maxWidthDiskCache,
      maxHeightDiskCache: maxHeightDiskCache,
      placeholder: (_, __) => _buildPlaceholder(context),
      errorWidget: (_, __, ___) => errorWidget ?? const SizedBox.shrink(),
    );
    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }

  Widget _buildPlaceholder(BuildContext context) {
    if (!shimmer) {
      return Container(
        width: width,
        height: height,
        color: context.appColors.surfaceSubtle,
      );
    }
    return Shimmer.fromColors(
      baseColor: context.isDark
          ? context.appColors.slate800
          : context.appColors.slate200,
      highlightColor: context.isDark
          ? context.appColors.slate700
          : context.appColors.slate100,
      child: Container(
        width: width,
        height: height,
        color: context.isDark
            ? context.appColors.slate800
            : context.appColors.slate100,
      ),
    );
  }
}
