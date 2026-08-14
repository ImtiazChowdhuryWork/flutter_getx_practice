// ============================================================================
// api_service.dart — the shared HTTP client (Dio) every service uses to
// talk to the Go API.
//
// WHY A SEPARATE "ApiService" FROM "AuthService": ApiService only knows
// about HTTP plumbing (base URL, timeouts, auto-attaching the auth token).
// It has zero knowledge of what "login" or "signup" even mean. AuthService
// (the next file) is the one that knows the actual endpoints and what to
// do with the responses. This split means if we ever added more features
// (e.g. a "posts" feature), we'd write a new PostsService that reuses this
// same ApiService instead of duplicating Dio setup.
//
// THE INTERCEPTOR IS THE KEY PIECE: without it, every single API call
// (except login/signup) would need to manually attach the saved JWT. By
// hooking into Dio's onRequest, every request automatically becomes
// authenticated once a token exists — see middleware/auth.go on the Go
// side, which is what actually reads/verifies this header.
// ============================================================================
import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../utils/app_constants.dart';
import 'storage_service.dart';

class ApiService {
  late final Dio dio;

  ApiService() {
    dio = Dio(
      BaseOptions(
        // Every dio.get('/profile') / dio.post('/login', ...) call below
        // gets this prefixed automatically -> http://localhost:8081/api/profile
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        // Runs right before EVERY request Dio sends, for any service that
        // reuses this Dio instance.
        onRequest: (options, handler) {
          final token = Get.find<StorageService>().getToken();
          if (token != null) {
            // Matches exactly what middleware/auth.go on the Go side
            // expects: "Authorization: Bearer <token>".
            options.headers['Authorization'] = 'Bearer $token';
          }
          // handler.next(...) tells Dio "continue sending this request" —
          // forgetting this call would silently hang every request forever.
          handler.next(options);
        },
      ),
    );
  }
}
