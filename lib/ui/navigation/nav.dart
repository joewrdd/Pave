import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';

import 'package:pave/ui/navigation/bin/navigation_bindings.dart';
import 'package:pave/ui/navigation/controller/nav_controller.dart';
import 'package:pave/ui/navigation/dimens/navigation_dimens.dart';
import 'package:pave/ui/navigation/widgets/bottom_nav_bar.dart';
import 'package:pave/utils/theme/extensions/extensions.dart';

class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<NavigationController>()) {
      NavigationBindings().dependencies();
    }
    // Safety net: ensure the native splash is removed even if this screen is
    // reached without going through SplashRouterScreen (idempotent).
    WidgetsBinding.instance
        .addPostFrameCallback((_) => FlutterNativeSplash.remove());
    final controller = Get.find<NavigationController>();
    _handleTabArguments(controller);

    return Scaffold(
      backgroundColor: context.colors.surface,
      body: Stack(
        children: [
          Obx(() => IndexedStack(
                index: controller.selectedIndex.value,
                children: controller.screens,
              )),
          Positioned(
            left: context.spacing.lg,
            right: context.spacing.lg,
            // Use currentTier.isTablet (enum getter) to avoid name collision
            // with GetX's `BuildContext.isTablet` extension.
            bottom: context.currentTier.isTablet
                ? context.bottomSafeArea + context.spacing.xxs
                : context.bottomSafeArea -
                    NavigationDimens.of(context).phoneBottomOverlap,
            child: BottomNavBar(controller: controller),
          ),
        ],
      ),
    );
  }

  void _handleTabArguments(NavigationController controller) {
    final args = Get.arguments;
    if (args is Map<String, dynamic> && args['tab'] is int) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.selectedIndex.value = args['tab'] as int;
      });
    }
  }
}
