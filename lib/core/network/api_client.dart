import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/api_endpoints.dart';
import 'interceptors/auth_interceptor.dart';

/// Holds the in-memory access token. The auth feature writes to it on login;
/// the [AuthInterceptor] reads from it on every request.
///
/// Kept in core so the single Dio instance can depend on it without importing
/// any feature — avoiding a core → feature dependency.
class AuthTokenNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? token) => state = token;
  void clear() => state = null;
}

final authTokenProvider =
    NotifierProvider<AuthTokenNotifier, String?>(AuthTokenNotifier.new);

/// The single shared [Dio] instance used for all REST calls.
///
/// Per project rules: there is exactly one Dio instance and all interceptors
/// (auth, etc.) are registered here.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      contentType: 'application/json',
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(() => ref.read(authTokenProvider)),
  );

  return dio;
});
