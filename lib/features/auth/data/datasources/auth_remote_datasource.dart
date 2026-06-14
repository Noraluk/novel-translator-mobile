import 'package:dio/dio.dart';

import 'package:novel_translator_mobile/core/constants/api_endpoints.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/social_provider.dart';
import 'package:novel_translator_mobile/features/auth/data/models/auth_session_model.dart';

abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> exchangeSocialToken({
    required SocialProvider provider,
    required String providerToken,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AuthSessionModel> exchangeSocialToken({
    required SocialProvider provider,
    required String providerToken,
  }) async {
    // ⚠️ TODO(auth): confirm this request/response shape with the backend team.
    //   Expected request:  POST /auth/social
    //                      { "provider": "<google|facebook|line>",
    //                        "token": "<provider id/access token>" }
    //   Expected response: AuthSessionModel JSON (see model for shape).
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.socialLogin,
        data: {'provider': provider.wireName, 'token': providerToken},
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
