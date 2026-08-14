// ============================================================================
// user_model.dart — the "M" in MVC: a plain data class describing a user.
//
// This mirrors models.User on the Go side (API/models/user.go), minus the
// password (the API never sends it to us — see that struct's `json:"-"`
// tag on Password).
//
// DATA FLOW: AuthService gets raw JSON back from Dio (a Map<String,
// dynamic>) after calling the Go API, and immediately turns it into a
// UserModel via UserModel.fromJson() — from that point on, the rest of the
// app (controllers, views, StorageService) only ever deals with this typed
// object, never raw JSON maps. toJson() is used the other direction, when
// StorageService needs to save a UserModel into GetStorage (which only
// stores JSON-like primitives/maps, not custom Dart objects directly).
// ============================================================================
class UserModel {
  final int id;
  final String name;
  final String email;

  UserModel({required this.id, required this.name, required this.email});

  /// Builds a UserModel from the JSON the Go API returns, e.g.
  /// {"id": 1, "name": "Santo", "email": "santo@example.com"}
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
    );
  }

  /// The reverse of fromJson — used when saving this user into GetStorage.
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email};
  }
}
