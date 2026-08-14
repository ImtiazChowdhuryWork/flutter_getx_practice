// ============================================================================
// auth_controller.dart — the "C" in MVC for the Login and Signup screens.
//
// A GetX Controller sits between a View (dumb UI, see app/views/auth/) and
// a Service (network calls, see app/services/auth_service.dart). Its job:
//   - hold UI STATE the view should react to (here: isLoading)
//   - expose ACTIONS the view can trigger (login, signup)
//   - decide what happens on success/failure (navigate, show an error)
//
// The View never calls AuthService directly — it only ever calls this
// controller's methods. That's what keeps "how do I POST to /login" (the
// Service's job) separate from "what happens on screen when login runs"
// (this Controller's job) separate from "what does the screen look like"
// (the View's job).
//
// CREATED BY: app/routes/app_pages.dart's binding, when the /login or
// /signup route is opened. LoginView and SignupView then find this same
// instance via Get.find<AuthController>().
// ============================================================================
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  /// .obs makes this an "observable" — wrapping it in Obx(() => ...) in a
  /// View means that widget rebuilds automatically whenever isLoading
  /// changes, with no setState() needed. Used to show a spinner on the
  /// submit button and disable it while a request is in flight.
  final RxBool isLoading = false.obs;

  Future<void> login({required String email, required String password}) async {
    isLoading.value = true; // Obx-wrapped widgets rebuild the instant this changes
    try {
      await _authService.login(email: email, password: password);
      // offAllNamed clears the entire navigation stack (Login, Signup,
      // etc.) and replaces it with just Home — so pressing the phone's
      // back button from Home doesn't take the user back to the login form.
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      // AuthService already turned this into a short, readable message
      // (see AuthService._readableError). We just strip Dart's default
      // "Exception: " prefix before showing it.
      Get.snackbar('Login failed', e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    try {
      await _authService.signup(name: name, email: email, password: password);
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      Get.snackbar('Signup failed', e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }
}
