// ============================================================================
// home_controller.dart — the "C" in MVC for the Home screen (both the Home
// tab and the Profile tab live under one controller, since they're really
// one screen with a bottom nav bar, not two separate routes).
//
// STATE THIS CONTROLLER OWNS:
//   selectedIndex -> which bottom-nav tab is active (0 = Home, 1 = Profile)
//   user          -> the logged-in user's info, shown on both tabs
//   isLoading     -> whether we're currently refreshing the profile from the API
//
// CREATED BY: app/routes/app_pages.dart's binding when the /home route
// opens. HomeView, HomeTabView, and ProfileTabView all share this SAME
// instance via Get.find<HomeController>() — that's how, e.g., the name
// typed in during signup shows up instantly on the Home tab.
// ============================================================================
import 'package:get/get.dart';

import '../models/user_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class HomeController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  final StorageService _storage = Get.find<StorageService>();

  final RxInt selectedIndex = 0.obs;
  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;

  /// GetX calls this automatically once, right when the controller is
  /// created (i.e. as soon as the Home route opens) — a good place for
  /// "load initial data" logic, similar to initState() for a StatefulWidget.
  @override
  void onInit() {
    super.onInit();
    // Show whatever we saved locally last time INSTANTLY (no network wait),
    // then quietly refresh it from the server in case it changed elsewhere.
    user.value = _storage.getUser();
    fetchProfile();
  }

  /// Called by CustomBottomNavBar's onTap in HomeView when the user taps a tab.
  void changeTab(int index) => selectedIndex.value = index;

  /// Calls GET /api/profile (a protected route — see AuthService.getProfile
  /// and the Go side's middleware.AuthMiddleware) to get the freshest user
  /// data straight from the database.
  Future<void> fetchProfile() async {
    isLoading.value = true;
    try {
      user.value = await _authService.getProfile();
    } catch (_) {
      // If the request fails (e.g. no internet, server down), we simply
      // keep showing the cached `user` from storage instead of blanking
      // the screen or showing an error — better UX for a background refresh.
    } finally {
      isLoading.value = false;
    }
  }

  /// Called by the "Log Out" button on the Profile tab (see profile_tab_view.dart).
  Future<void> logout() async {
    await _authService.logout(); // clears the saved token + user
    Get.offAllNamed(AppRoutes.login); // wipe the nav stack, show Login
  }
}
