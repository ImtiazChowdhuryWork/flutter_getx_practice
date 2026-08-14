// ============================================================================
// profile_tab_view.dart — content shown for the "Profile" bottom-nav tab.
//
// Shows the logged-in user's name/email (fetched via GET /api/profile, a
// PROTECTED endpoint — proving the JWT auth flow works end-to-end) and a
// Log Out button.
// ============================================================================
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/home_controller.dart';
import '../../utils/app_colors.dart';
import '../../widgets/custom_button.dart';

class ProfileTabView extends StatelessWidget {
  const ProfileTabView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Obx(() {
        // Reading .value here (inside Obx) is what makes this whole
        // builder re-run whenever HomeController.user or .isLoading changes.
        final user = controller.user.value;

        return Column(
          children: [
            const SizedBox(height: 24),
            const CircleAvatar(
              radius: 45,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.person, size: 50, color: AppColors.white),
            ),
            const SizedBox(height: 20),
            // Show a spinner only on the very first load (no cached user
            // yet); once we have ANY user data (even stale/cached), prefer
            // showing that over a spinner during background refreshes.
            if (controller.isLoading.value && user == null)
              const CircularProgressIndicator()
            else ...[
              Text(
                user?.name ?? '-',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 4),
              Text(
                user?.email ?? '-',
                style: const TextStyle(fontSize: 15, color: AppColors.textLight),
              ),
            ],
            const SizedBox(height: 40),
            // Tapping this calls HomeController.logout(), which clears
            // GetStorage and navigates back to the Login screen.
            CustomButton(
              text: 'Log Out',
              onPressed: controller.logout,
            ),
          ],
        );
      }),
    );
  }
}
