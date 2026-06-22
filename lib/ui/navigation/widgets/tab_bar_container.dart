import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:pave/ui/navigation/controller/nav_controller.dart';
import 'package:pave/ui/navigation/dimens/navigation_dimens.dart';
import 'package:pave/ui/shared/icons/pave_icon.dart';
import 'package:pave/utils/constants/colors.dart';
import 'package:pave/utils/theme/extensions/extensions.dart';

/// Icon-only floating tab bar with a neon "selected slot" that glides behind
/// the active icon (open_eats pattern, ClickHouse styling).
class TabBarContainer extends StatelessWidget {
  const TabBarContainer({super.key, required this.controller});

  final NavigationController controller;

  static const _icons = [
    PaveIconShape.home,
    PaveIconShape.discover,
    PaveIconShape.search,
    PaveIconShape.profile,
  ];

  @override
  Widget build(BuildContext context) {
    final dims = NavigationDimens.of(context);
    final height = context.componentSizes.bottomNavHeight;
    final radius = BorderRadius.circular(context.radii.full);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: context.shadows.navBar,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: context.blurs.medium,
            sigmaY: context.blurs.medium,
          ),
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: context.appColors.surfaceContainer
                  .withValues(alpha: context.opacity.glassStrong),
              borderRadius: radius,
              border: Border.all(
                color: context.appColors.borderDefault,
                width: context.borders.thin,
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final slot = (w - 2 * dims.pillEdgeInset) / _icons.length;
                final pillTop = (height - dims.pillHeight) / 2;

                return Obx(() {
                  final index = controller.selectedIndex.value;
                  final center = dims.pillEdgeInset + slot * index + slot / 2;
                  final pillLeft = center - dims.pillWidth / 2;

                  return Stack(
                    children: [
                      // Gliding neon selected pill (open_eats-style rounded pill)
                      AnimatedPositioned(
                        duration: context.motion.slow,
                        curve: Curves.easeOutCubic,
                        left: pillLeft,
                        top: pillTop,
                        child: Container(
                          width: dims.pillWidth,
                          height: dims.pillHeight,
                          decoration: BoxDecoration(
                            color: ConstantColors.neonVolt.withValues(alpha: 0.14),
                            borderRadius:
                                BorderRadius.circular(context.radii.full),
                            border: Border.all(
                              color: ConstantColors.neonVolt,
                              width: context.borders.focus,
                            ),
                            boxShadow: context.glows.neonSoft,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: dims.pillEdgeInset,
                        ),
                        child: Row(
                          children: [
                            for (var i = 0; i < _icons.length; i++)
                              Expanded(
                                child: _NavIcon(
                                  shape: _icons[i],
                                  size: dims.iconSize,
                                  selected: index == i,
                                  onTap: () {
                                    if (index == i) return;
                                    HapticFeedback.selectionClick();
                                    controller.selectedIndex.value = i;
                                  },
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                });
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.shape,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final PaveIconShape shape;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: AnimatedScale(
          scale: selected ? 1.1 : 1.0,
          duration: context.motion.normal,
          curve: Curves.easeOut,
          child: PaveIcon(
            shape,
            size: size,
            active: selected,
            glow: selected,
            color: selected ? null : context.appColors.iconMuted,
          ),
        ),
      ),
    );
  }
}
