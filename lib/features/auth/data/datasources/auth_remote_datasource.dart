import 'package:dio/dio.dart';

import 'package:novel_translator_mobile/core/constants/api_endpoints.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/auth/data/models/auth_session_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> exchangeSocialToken({required String providerToken});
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
        data: {
          // Backend expects the real Firebase ID token in the "id_token" field.
          'id_token': providerToken,
        },
      );
      return AuthSessionModel.fromJson(res.data!);
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Social login request failed',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
