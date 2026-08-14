// ============================================================================
// home_tab_view.dart — content shown for the "Home" bottom-nav tab.
//
// Intentionally simple: it just greets the logged-in user by name, proving
// the data that came back from the Go API (via AuthController -> AuthService
// -> HomeController.user) made it all the way to the screen.
// ============================================================================
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/home_controller.dart';
import '../../utils/app_colors.dart';

class HomeTabView extends StatelessWidget {
  const HomeTabView({super.key});

  @override
  Widget build(BuildContext context) {
    // Reuses the HomeController that HomeView already found — Get.find()
    // always returns the same registered instance, it never creates a new one.
    final controller = Get.find<HomeController>();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.waving_hand_rounded, size: 56, color: AppColors.primary),
            const SizedBox(height: 16),
            // Obx here means: as soon as HomeController.fetchProfile()
            // finishes (in onInit()) and updates `user`, this Text
            // rebuilds automatically from "Welcome, there!" to the real name.
            Obx(
              () => Text(
                'Welcome, ${controller.user.value?.name ?? 'there'}!',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "You're logged in. Use the tabs below to check your profile.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: AppColors.textLight),
            ),
          ],
        ),
      ),
    );
  }
}
