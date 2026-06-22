import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/ui/shared/widgets/pave_pressable.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/theme_context.dart';

/// Premium book cover card. Sharp 8px cover with charcoal containment; the
/// `featured` variant gets the neon-highlight border + glow (ClickHouse
/// "selected card" treatment). Missing covers fall back to a tasteful neon
/// title plate, never a broken image.
class PaveBookCard extends StatelessWidget {
  const PaveBookCard({
    super.key,
    required this.title,
    required this.author,
    this.coverUrl,
    this.width = 132,
    this.saved = false,
    this.featured = false,
    this.onTap,
    this.onToggleSave,
  });

  final String title;
  final String author;
  final String? coverUrl;
  final double width;
  final bool saved;
  final bool featured;
  final VoidCallback? onTap;
  final VoidCallback? onToggleSave;

  @override
  Widget build(BuildContext context) {
    final radius = context.radii.card;
    return PavePressable(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                boxShadow: featured ? context.glows.neon : null,
              ),
              child: AspectRatio(
                aspectRatio: 0.66,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (coverUrl != null && coverUrl!.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: coverUrl!,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => _plate(context, title),
                          errorWidget: (_, __, ___) => _plate(context, title),
                        )
                      else
                        _plate(context, title),
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(radius),
                            border: Border.all(
                              color: featured
                                  ? ConstantColors.neonVolt
                                  : context.appColors.borderDefault,
                              width: featured
                                  ? context.borders.focus
                                  : context.borders.thin,
                            ),
                          ),
                        ),
                      ),
                      if (onToggleSave != null)
                        Positioned(
                          top: context.spacing.xs,
                          right: context.spacing.xs,
                          child: _SaveBadge(
                            saved: saved,
                            onTap: onToggleSave!,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: context.spacing.sm),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.titleSmall?.copyWith(
                color: context.appColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: context.spacing.xxs),
            Text(
              author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.bodySmall?.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _plate(BuildContext context, String title) {
    return Container(
      alignment: Alignment.bottomLeft,
      padding: EdgeInsets.all(context.spacing.sm),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ConstantColors.chElevated,
            ConstantColors.chBlack,
          ],
        ),
      ),
      child: Text(
        title,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: context.textStyles.titleSmall?.copyWith(
          color: ConstantColors.neonVolt.withValues(alpha: 0.85),
          fontWeight: FontWeight.w700,
          height: 1.1,
        ),
      ),
    );
  }
}

class _SaveBadge extends StatelessWidget {
  const _SaveBadge({required this.saved, required this.onTap});
  final bool saved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: saved ? 'Remove from saved' : 'Save book',
      child: PavePressable(
        onTap: onTap,
        scale: 0.85,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: ConstantColors.glassDark,
            shape: BoxShape.circle,
            border: Border.all(
              color: saved
                  ? ConstantColors.neonVolt
                  : context.appColors.borderDefault,
              width: context.borders.thin,
            ),
            boxShadow: saved ? context.glows.neonSoft : null,
          ),
          child: PaveIcon(
            saved ? PaveIconShape.saved : PaveIconShape.save,
            size: 16,
            active: saved,
            style: PaveIconStyle.circuit,
          ),
        ),
      ),
    );
  }
}
