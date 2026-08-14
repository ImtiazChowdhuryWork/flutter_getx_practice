// ============================================================================
// auth_service.dart — the only file that knows the Go API's actual auth
// endpoints (/signup, /login, /profile) and their JSON shapes.
//
// DATA FLOW for, e.g., login:
//   LoginView (UI) calls AuthController.login()
//     -> AuthController calls AuthService.login()
//        -> AuthService POSTs to /login via ApiService's Dio instance
//           -> Go's controllers.Login() (API/controllers/auth_controller.go)
//              checks the password, returns {token, user} JSON
//        <- AuthService parses that into a UserModel, saves the token +
//           user into StorageService (so it survives app restarts)
//     <- AuthController navigates to the Home screen
//
// Controllers never call Dio directly — they always go through a Service
// like this one. That keeps "how do we talk to the network" separate from
// "what happens in the UI when login succeeds/fails" (the Controller's job).
// ============================================================================
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response; // `Response` also exists in
// get's own HTTP client, which we don't use — hiding it avoids Dart
// complaining about which `Response` class we mean below.

import '../models/user_model.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  // Grabs the shared Dio instance ApiService set up (with the base URL +
  // auth-token interceptor already configured) instead of creating a new one.
  final Dio _dio = Get.find<ApiService>().dio;
  final StorageService _storage = Get.find<StorageService>();

  /// Calls POST /api/signup. Matches models.SignupRequest on the Go side.
  Future<UserModel> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _post('/signup', {
      'name': name,
      'email': email,
      'password': password,
    });
    return _saveAuthResponse(response);
  }

  /// Calls POST /api/login. Matches models.LoginRequest on the Go side.
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _post('/login', {
      'email': email,
      'password': password,
    });
    return _saveAuthResponse(response);
  }

  /// Calls GET /api/profile. This is a PROTECTED route on the Go side
  /// (wrapped with AuthMiddleware) — it only succeeds because ApiService's
  /// interceptor automatically attached our saved token as an
  /// Authorization header. Used by HomeController to refresh the user's
  /// info from the server (rather than only trusting the locally cached copy).
  Future<UserModel> getProfile() async {
    try {
      final response = await _dio.get('/profile');
      final user = UserModel.fromJson(response.data as Map<String, dynamic>);
      await _storage.saveUser(user); // keep the local cache fresh too
      return user;
    } on DioException catch (e) {
      throw Exception(_readableError(e));
    }
  }

  /// Clears the saved token + user. Called by HomeController.logout().
  /// After this, StorageService.isLoggedIn is false, so a restarted app
  /// would show the Login screen again.
  Future<void> logout() async {
    await _storage.clear();
  }

  /// Shared POST helper for signup/login, since both follow the exact same
  /// "send JSON, translate errors" pattern.
  Future<Response> _post(String path, Map<String, dynamic> data) async {
    try {
      return await _dio.post(path, data: data);
    } on DioException catch (e) {
      throw Exception(_readableError(e));
    }
  }

  /// Both signup and login return the same shape from the Go API:
  /// { "token": "...", "user": { "id", "name", "email" } }
  /// (see models.AuthResponse in API/models/user.go). This pulls both
  /// pieces out and persists them via StorageService, so the rest of the
  /// app can treat "logged in" as simply "StorageService.isLoggedIn == true".
  Future<UserModel> _saveAuthResponse(Response response) async {
    final data = response.data as Map<String, dynamic>;
    final token = data['token'] as String;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);

    await _storage.saveToken(token);
    await _storage.saveUser(user);

    return user;
  }

  /// Turns a raw DioException into a short, human-readable message that's
  /// safe to show directly in a Get.snackbar (see AuthController).
  String _readableError(DioException e) {
    // The Go API sends errors as {"error": "some message"} (see
    // utils.Error in API/utils/response.go) — prefer showing that exact
    // message, since the server already wrote it to be user-facing
    // (e.g. "invalid email or password").
    final data = e.response?.data;
    if (data is Map && data['error'] != null) {
      return data['error'].toString();
    }
    // No response at all usually means the Go API isn't running, or the
    // baseUrl in app_constants.dart doesn't match how the phone/emulator
    // can reach it.
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.connectionError) {
      return 'Could not reach the server. Is the API running?';
    }
    return e.message ?? 'Something went wrong';
  }
}
