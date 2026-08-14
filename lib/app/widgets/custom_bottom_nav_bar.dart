// ============================================================================
// custom_bottom_nav_bar.dart — the Home/Profile tab bar shown on the Home
// screen.
//
// This is a thin wrapper around Flutter's built-in BottomNavigationBar,
// pre-configured with our two tabs and app colors. Pulling it into its own
// widget keeps HomeView's build() method short and means the nav bar's
// look is defined in exactly one place.
//
// USED BY: HomeView (app/views/home/home_view.dart), which passes
// `currentIndex: controller.selectedIndex.value` and
// `onTap: controller.changeTab` — this widget itself holds NO state, it
// just reports taps upward for HomeController to act on.
// ============================================================================
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textLight,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
      ],
    );
  }
}
