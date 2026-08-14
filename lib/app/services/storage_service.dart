// ============================================================================
// storage_service.dart — the only file in the app that talks to GetStorage
// directly.
//
// WHY WRAP IT: GetStorage is just a generic key-value box (like a mini
// database of string keys -> JSON-ish values). Wrapping it here means the
// rest of the app calls typed, meaningful methods (saveToken, getUser, ...)
// instead of sprinkling raw `_box.read('token')` string-key lookups
// everywhere — if we ever swap GetStorage for something else, only this
// file changes.
//
// WHO USES THIS:
//   - main.dart reads `isLoggedIn` once at startup to decide the first screen.
//   - api_service.dart reads getToken() on every outgoing request, to
//     attach it as the Authorization header.
//   - auth_service.dart calls saveToken/saveUser after a successful
//     login/signup, and clear() on logout.
//   - home_controller.dart reads getUser() to show cached data instantly
//     before the fresh /api/profile request finishes.
// ============================================================================
import 'package:get_storage/get_storage.dart';

import '../models/user_model.dart';

class StorageService {
  // GetStorage() here re-opens the SAME on-device box that main.dart
  // initialized with GetStorage.init() — it's backed by a real file on
  // disk, so this data survives closing and reopening the app.
  final GetStorage _box = GetStorage();

  static const String _tokenKey = 'token';
  static const String _userKey = 'user';

  /// The JWT returned by the Go API at login/signup, or null if never logged in.
  String? getToken() => _box.read<String>(_tokenKey);

  Future<void> saveToken(String token) => _box.write(_tokenKey, token);

  /// The last known logged-in user, rebuilt from the JSON map GetStorage
  /// stored (see UserModel.toJson/fromJson).
  UserModel? getUser() {
    final data = _box.read<Map<String, dynamic>>(_userKey);
    if (data == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> saveUser(UserModel user) => _box.write(_userKey, user.toJson());

  /// True if we have a saved token — used by main.dart to skip straight to
  /// the Home screen on app restart instead of showing Login again.
  bool get isLoggedIn => getToken() != null;

  /// Wipes the token + user. Called on logout (see HomeController.logout()).
  Future<void> clear() async {
    await _box.remove(_tokenKey);
    await _box.remove(_userKey);
  }
}
