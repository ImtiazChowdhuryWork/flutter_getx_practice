// ============================================================================
// app_constants.dart — where the Go API actually lives, as far as this app
// is concerned.
//
// USED BY: app/services/api_service.dart, which passes this as Dio's
// baseUrl. Every request AuthService makes (e.g. `_dio.post('/signup')`)
// gets this prefixed automatically, so the final URL becomes
// "http://localhost:8081/api/signup".
//
// WHY THIS CAN'T ALWAYS BE "localhost": "localhost" means "this same
// device" — which is only the same machine as the Go API when running on
// desktop or Chrome. An Android emulator has its OWN "localhost" separate
// from your PC's, and a physical phone has yet another one — see the
// options below.
// ============================================================================
class AppConstants {
  AppConstants._();

  // If you run the Go API on the same machine:
  // - Windows/macOS/Linux desktop or Chrome -> http://localhost:8081
  // - Android emulator                       -> http://10.0.2.2:8081
  //   (10.0.2.2 is a special alias the Android emulator maps back to your
  //   host machine's localhost.)
  // - Physical phone over USB -> http://localhost:8081, PROVIDED you ran
  //   `adb reverse tcp:8081 tcp:8081` first, which tells the phone
  //   "forward your localhost:8081 to the computer's localhost:8081 over
  //   the USB cable". Without that, use the computer's LAN IP instead
  //   (e.g. http://192.168.1.23:8081), with the phone on the same Wi-Fi.
  static const String baseUrl = 'http://localhost:8081/api';
}
