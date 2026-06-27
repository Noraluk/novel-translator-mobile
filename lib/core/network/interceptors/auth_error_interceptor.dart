import 'package:dio/dio.dart';
import 'package:novel_translator_mobile/shared/app_messenger.dart';

/// Surfaces an app-wide "no access" message whenever a request is rejected
/// with 401, then lets the error continue propagating to the caller.
class AuthErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      showUnauthorizedMessage();
    }
    handler.next(err);
  }
}
