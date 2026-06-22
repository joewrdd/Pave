import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:pave/data/shared/controller/base_controller.dart';
import 'package:pave/ui/discover/screens/discover_screen.dart';
import 'package:pave/ui/home/screens/home_screen.dart';
import 'package:pave/ui/profile/screens/profile_screen.dart';
import 'package:pave/ui/search/screens/search_screen.dart';

/// 4-tab bottom navigation controller — index-aligned with `BottomNavBar._tabs`
/// (Home / Discover / Search / Profile). Tabs are kept alive across switches
/// via the parent's IndexedStack-style swap so scroll position persists.
class NavigationController extends BaseController {
  final Rx<int> selectedIndex = 0.obs;

  final List<Widget> screens = const [
    HomeScreen(),
    DiscoverScreen(),
    SearchScreen(),
    ProfileScreen(),
  ];

  @override
  void onClose() {
    selectedIndex.close();
    super.onClose();
  }
}
