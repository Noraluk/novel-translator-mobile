import 'package:dio/dio.dart';

import 'package:novel_translator_mobile/core/constants/api_endpoints.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/auth/data/models/auth_session_model.dart';

class AuthRefreshTokenResult {
  const AuthRefreshTokenResult({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
}

abstract interface class AuthRemoteDataSource {
  Future<AuthSessionModel> exchangeSocialToken({required String providerToken});
  Future<AuthRefreshTokenResult> refreshToken({required String refreshToken});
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
        options: Options(extra: const {'skipAuth': true}),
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
  Future<AuthRefreshTokenResult> refreshToken({
    required String refreshToken,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.refresh,
        data: {'refresh_token': refreshToken},
        options: Options(extra: const {'skipAuth': true}),
      );
      final data = res.data!;
      final expiresIn = data['expires_in'] as num;
      return AuthRefreshTokenResult(
        accessToken: data['access_token'] as String,
        refreshToken: data['refresh_token'] as String,
        expiresAt: DateTime.now().add(Duration(seconds: expiresIn.toInt())),
      );
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Refresh token request failed',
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
