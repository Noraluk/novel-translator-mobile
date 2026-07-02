import 'package:dio/dio.dart';

/// Lets auth errors continue propagating so each screen can decide how to
/// present guest-only or signed-out states.
class AuthErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err);
  }
}
