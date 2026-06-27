import 'package:dio/dio.dart';
import 'package:novel_translator_mobile/core/constants/api_endpoints.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/translator/data/models/gemini_usage_model.dart';

class GeminiUsageRemoteDataSource {
  const GeminiUsageRemoteDataSource(this._dio);
  final Dio _dio;

  Future<GeminiUsageModel> fetchUsage() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.geminiUsage,
      );

      return GeminiUsageModel.fromJson(res.data!);
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load usage',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
