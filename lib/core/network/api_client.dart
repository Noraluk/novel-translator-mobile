import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/api_endpoints.dart';
import 'interceptors/auth_error_interceptor.dart';
import 'interceptors/auth_interceptor.dart';

class AuthTokenNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? token) => state = token;
  void clear() => state = null;
}

final authTokenProvider = NotifierProvider<AuthTokenNotifier, String?>(
  AuthTokenNotifier.new,
);

class AuthInvalidTokenSignalNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void notify() => state++;
}

final authInvalidTokenSignalProvider =
    NotifierProvider<AuthInvalidTokenSignalNotifier, int>(
      AuthInvalidTokenSignalNotifier.new,
    );

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      contentType: 'application/json',
    ),
  );

  dio.interceptors.add(AuthInterceptor(() => ref.read(authTokenProvider)));
  dio.interceptors.add(
    AuthErrorInterceptor(
      onInvalidToken: () {
        ref.read(authTokenProvider.notifier).clear();
        ref.read(authInvalidTokenSignalProvider.notifier).notify();
      },
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
        logPrint: (o) => debugPrint(o.toString()),
      ),
    );
  }

  return dio;
});
