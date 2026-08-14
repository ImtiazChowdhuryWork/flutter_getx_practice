// ============================================================================
// app_routes.dart — the names of every screen in the app, as plain string
// constants.
//
// WHY NOT JUST USE THE STRINGS DIRECTLY: typing Get.toNamed('/login')
// everywhere is easy to typo (e.g. '/Login' or '/login/'), and the typo
// only shows up as a silent runtime "route not found" instead of a compile
// error. Using AppRoutes.login instead means autocomplete works and a typo
// becomes an immediate compile error.
//
// USED BY: app_pages.dart (to register each screen under one of these
// names) and every controller/view that navigates (Get.toNamed,
// Get.offAllNamed).
// ============================================================================
abstract class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
}
