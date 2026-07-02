import 'package:dio/dio.dart';

import 'package:novel_translator_mobile/core/constants/api_endpoints.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/auth/data/models/auth_session_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> exchangeSocialToken({required String providerToken});
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AuthSessionModel> exchangeSocialToken({
    required String providerToken,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.socialLogin,
        data: {'id_token': providerToken},
      );
      return AuthSessionModel.fromJson(res.data!);
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Social login request failed',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post<void>(ApiEndpoints.logout);
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Logout request failed',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
