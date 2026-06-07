import 'package:dio/dio.dart';

/// Attaches the bearer token (when present) to every outgoing request.
///
/// The token is supplied lazily via [tokenProvider] so the interceptor stays
/// decoupled from where the token is stored.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this.tokenProvider);

  /// Returns the current access token, or `null` when unauthenticated.
  final String? Function() tokenProvider;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = tokenProvider();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
