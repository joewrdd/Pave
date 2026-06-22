import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'package:pave/ui/navigation/controller/nav_controller.dart';
import 'package:pave/ui/navigation/widgets/ai_button.dart';
import 'package:pave/ui/navigation/widgets/tab_bar_container.dart';
import 'package:pave/routes/routes.dart';
import 'package:pave/utils/theme/extensions/extensions.dart';

/// Floating icon-only nav: a glass tab pill with a gliding neon selected-slot,
/// plus a circular "Ask Pave" AI button (open_eats layout, ClickHouse styling).
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key, required this.controller});

  final NavigationController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.componentSizes.bottomNavHeight,
      child: Row(
        children: [
          Expanded(child: TabBarContainer(controller: controller)),
          SizedBox(width: context.spacing.sm),
          AiButton(
            onPressed: () => Get.toNamed<dynamic>(CustomRoutes.chat),
          ),
        ],
      ),
    );
  }
}
