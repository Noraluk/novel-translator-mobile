import 'package:dio/dio.dart';

class AuthErrorInterceptor extends Interceptor {
  AuthErrorInterceptor({required this.onInvalidToken});

  final void Function() onInvalidToken;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.requestOptions.extra['skipAuth'] != true && _isInvalidToken(err)) {
      onInvalidToken();
    }
    handler.next(err);
  }

  bool _isInvalidToken(DioException err) {
    final data = err.response?.data;
    if (data is! Map<String, dynamic>) return false;

    final error = data['error'];
    if (error is! Map<String, dynamic>) return false;

    return error['code'] == 'invalid_token';
  }
}
