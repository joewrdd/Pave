import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_book_skeleton.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// The Discover "pick of the week" editorial hero — a large bloom card with a
/// glowing cover, overline, and CTA.
class DiscoverHero extends StatelessWidget {
  const DiscoverHero({
    super.key,
    required this.book,
    required this.loading,
    required this.onTap,
  });

  final BookModel? book;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(context.radii.card);
    if (loading || book == null) {
      return _shell(context, radius, child: const PaveBookSkeleton(width: 86));
    }
    final b = book!;
    return PavePressable(
      onTap: onTap,
      scale: 0.99,
      child: _shell(
        context,
        radius,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(context.radii.xs),
                boxShadow: context.glows.neonSoft,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(context.radii.xs),
                child: SizedBox(
                  width: 92,
                  height: 138,
                  child: b.hasCover
                      ? CachedNetworkImage(
                          imageUrl: b.bestCover!,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => _plate(context),
                          placeholder: (_, __) => _plate(context),
                        )
                      : _plate(context),
                ),
              ),
            ),
            SizedBox(width: context.spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PICK OF THE WEEK',
                    style: context.textStyles.labelSmall?.copyWith(
                      color: ConstantColors.neonVolt,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: context.spacing.sm),
                  Text(
                    b.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.headlineSmall?.copyWith(
                      color: context.appColors.neutralWhite,
                      height: 1.15,
                    ),
                  ),
                  SizedBox(height: context.spacing.xxs),
                  Text(
                    b.authorLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: context.appColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: context.spacing.md),
                  Row(
                    children: [
                      Text(
                        'Read more',
                        style: context.textStyles.labelLarge?.copyWith(
                          color: ConstantColors.neonVolt,
                        ),
                      ),
                      SizedBox(width: context.spacing.xs),
                      const PaveIcon(
                        PaveIconShape.chevronRight,
                        size: 16,
                        active: true,
                        style: PaveIconStyle.circuit,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shell(
    BuildContext context,
    BorderRadius radius, {
    required Widget child,
  }) {
    // Frosted glass-white panel: backdrop blur + translucent white fill +
    // soft top sheen + white hairline border (no neon / purple bloom). No outer
    // neon glow — it would get frosted into the panel and tint it olive.
    return ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: context.blurs.medium,
            sigmaY: context.blurs.medium,
          ),
          child: Container(
            padding: EdgeInsets.all(context.spacing.md),
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.10),
                  Colors.white.withValues(alpha: 0.03),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.18),
                width: context.borders.thin,
              ),
            ),
            child: child,
          ),
        ),
      );
  }

  Widget _plate(BuildContext context) => Container(
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: ConstantColors.chElevated),
        child: const PaveIcon(PaveIconShape.aiMark, size: 22, active: true),
      );
}
