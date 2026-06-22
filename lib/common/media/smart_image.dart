import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:pave/utils/theme/extensions/extensions.dart';

/// Picks `Image.asset` or `CachedNetworkImage` based on URL prefix so the
/// same call site works for local mock assets AND remote backend URLs.
///
/// Loading + error placeholders match the resolved image's `width` / `height`
/// so layout doesn't shift between states.
class SmartImage extends StatelessWidget {
  const SmartImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.errorBuilder,
    this.semanticLabel,
    this.placeholderColor,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final ImageErrorWidgetBuilder? errorBuilder;
  final String? semanticLabel;
  final Color? placeholderColor;

  static bool isNetworkUrl(String url) =>
      url.startsWith('http://') || url.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final fallback = placeholderColor ?? context.appColors.slate200;

    if (isNetworkUrl(url)) {
      return CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) => SizedBox(
          width: width,
          height: height,
          child: ColoredBox(color: fallback),
        ),
        errorWidget: (innerContext, _, error) {
          final builder = errorBuilder;
          if (builder != null) return builder(innerContext, error, null);
          return SizedBox(
            width: width,
            height: height,
            child: ColoredBox(color: fallback),
          );
        },
      );
    }
    return Image.asset(
      url,
      width: width,
      height: height,
      fit: fit,
      semanticLabel: semanticLabel,
      errorBuilder: errorBuilder,
    );
  }
}

/// `ImageProvider` form for `DecorationImage` and other API surfaces that
/// take a provider rather than a widget. Same routing rule as [SmartImage].
ImageProvider smartImageProvider(String url) {
  if (SmartImage.isNetworkUrl(url)) return CachedNetworkImageProvider(url);
  return AssetImage(url);
}
