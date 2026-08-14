// ============================================================================
// app_pages.dart — connects each route name (from app_routes.dart) to:
//   1. the screen widget to show (`page:`)
//   2. the controller(s) that screen needs (`binding:`)
//
// WHAT A "BINDING" DOES: GetX doesn't create controllers automatically —
// something has to call Get.put(SomeController()) before a screen's
// Get.find<SomeController>() calls would work. A binding is just "the code
// that runs right before the page builds", so the controller already
// exists by the time the View's build() method calls Get.find().
//
// This file is read once by main.dart (`getPages: AppPages.pages`) and is
// the reason Get.toNamed(AppRoutes.signup) knows both WHAT to show and
// WHICH controller to prepare.
// ============================================================================
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/home_controller.dart';
import '../views/auth/login_view.dart';
import '../views/auth/signup_view.dart';
import '../views/home/home_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final pages = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      // A fresh AuthController for the login screen. If the user then
      // navigates to Signup, that route's own binding below puts ANOTHER
      // fresh AuthController (Get.put replaces the old one) — each auth
      // screen gets its own clean isLoading state.
      binding: BindingsBuilder(() {
        Get.put(AuthController());
      }),
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => const SignupView(),
      binding: BindingsBuilder(() {
        Get.put(AuthController());
      }),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      // One HomeController shared by HomeView + HomeTabView + ProfileTabView
      // for as long as the user stays on the Home screen.
      binding: BindingsBuilder(() {
        Get.put(HomeController());
      }),
    ),
  ];
}
