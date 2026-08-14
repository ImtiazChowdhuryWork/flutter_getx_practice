// ============================================================================
// home_view.dart — the "shell" screen shown after login: an app bar, the
// currently selected tab's content, and the bottom navigation bar.
//
// This is the ONE screen (one route, AppRoutes.home) that contains both
// "tabs" the user asked for — Home and Profile aren't separate routes,
// they're just two widgets swapped in and out of `body:` based on
// HomeController.selectedIndex. This is simpler than GetX nested
// navigation for a 2-tab app, and it means HomeController (and its cached
// `user`) stays alive the whole time the user is switching tabs.
// ============================================================================
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/home_controller.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_bottom_nav_bar.dart';
import 'home_tab_view.dart';
import 'profile_tab_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  // `const` here means these lists are built once, not rebuilt every time
  // Obx below reacts to a change — only the Scaffold's app bar title, body
  // selection, and nav bar index actually update.
  static const _tabs = [HomeTabView(), ProfileTabView()];
  static const _titles = ['Home', 'Profile'];

  @override
  Widget build(BuildContext context) {
    // Finds the SAME HomeController instance app_pages.dart's binding
    // created for this route — HomeTabView and ProfileTabView do the same,
    // so all three widgets share one source of truth.
    final controller = Get.find<HomeController>();

    // The whole Scaffold is wrapped in Obx so that tapping a nav item
    // (which changes controller.selectedIndex) rebuilds the title, body,
    // and highlighted nav icon together, in one pass.
    return Obx(
      () => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(_titles[controller.selectedIndex.value]),
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
        ),
        body: _tabs[controller.selectedIndex.value],
        bottomNavigationBar: CustomBottomNavBar(
          currentIndex: controller.selectedIndex.value,
          onTap: controller.changeTab,
        ),
      ),
    );
  }
}
