// ============================================================================
// main.dart — the entry point of the whole Flutter app.
//
// This is what runs first when the app launches. Its job:
//   1. Initialize GetStorage (the local key-value storage GetStorage package
//      uses to persist the login token between app restarts).
//   2. Register the "global services" with GetX's dependency injection
//      (Get.put) so any Controller, anywhere in the app, can grab them with
//      Get.find() without us having to pass them around manually.
//   3. Decide the FIRST screen to show: Home if we already have a saved
//      token (user was logged in before and closed the app), Login
//      otherwise.
//   4. Start the app with GetMaterialApp, which is what makes Get.toNamed(),
//      Get.snackbar(), etc. work anywhere in the widget tree.
//
// APP-WIDE DATA FLOW (how the pieces connect):
//
//   main.dart
//     |  Get.put(...)
//     v
//   StorageService  <---- wraps GetStorage (saves/reads token + user on device)
//   ApiService      <---- wraps Dio (the HTTP client), auto-attaches the
//                          saved token to every request via an interceptor
//   AuthService     <---- uses ApiService.dio to call the Go API's
//                          /signup /login /profile endpoints, and uses
//                          StorageService to persist the result
//     |
//     v
//   Controllers (AuthController, HomeController) — created per-screen via
//   the bindings in app/routes/app_pages.dart. They call AuthService and
//   expose .obs (observable) state that the Views rebuild around with Obx().
//     |
//     v
//   Views (LoginView, SignupView, HomeView, ...) — pure UI. They read
//   controller state and call controller methods; they never talk to
//   AuthService or Dio directly. This is the MVC split this project follows:
//     Model      -> app/models        (plain data classes)
//     View       -> app/views         (widgets only)
//     Controller -> app/controllers   (state + actions, talks to services)
// ============================================================================
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/services/api_service.dart';
import 'app/services/auth_service.dart';
import 'app/services/storage_service.dart';
import 'app/utils/app_colors.dart';

Future<void> main() async {
  // Flutter needs its bindings ready before we can await any plugin (like
  // GetStorage, which reads/writes a file) before runApp() is called.
  WidgetsFlutterBinding.ensureInitialized();

  // Opens (or creates) the on-device storage box GetStorage reads/writes
  // to. Must finish before StorageService is used below.
  await GetStorage.init();

  // Register services ONCE, for the lifetime of the app. Get.put() both
  // creates the instance and makes it retrievable anywhere via
  // Get.find<TheType>() — that's how, e.g., AuthService finds StorageService
  // without main.dart having to wire them together manually.
  //
  // Order matters here: ApiService's Dio interceptor calls
  // Get.find<StorageService>() to read the token, and AuthService calls
  // Get.find<ApiService>() for its Dio instance — so StorageService must be
  // put before ApiService, and ApiService before AuthService.
  final storageService = Get.put(StorageService());
  Get.put(ApiService());
  Get.put(AuthService());

  // If a token is already saved on this device (from a previous session),
  // skip the login screen entirely and go straight to Home.
  runApp(MyApp(isLoggedIn: storageService.isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    // GetMaterialApp replaces the usual MaterialApp. It adds GetX's
    // navigation (Get.toNamed, Get.offAllNamed, ...), snackbars
    // (Get.snackbar), and dependency injection support on top of a normal
    // Flutter app — nothing else in this project needs a special wrapper.
    return GetMaterialApp(
      title: 'Practice App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
        scaffoldBackgroundColor: AppColors.background,
        useMaterial3: true,
      ),
      // The very first screen shown when the app opens.
      initialRoute: isLoggedIn ? AppRoutes.home : AppRoutes.login,
      // The full list of named routes -> screens + their controller
      // bindings. See app/routes/app_pages.dart.
      getPages: AppPages.pages,
    );
  }
}
