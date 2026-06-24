import 'package:dio/dio.dart';
import 'package:novel_translator_mobile/core/constants/api_endpoints.dart';
import 'package:novel_translator_mobile/core/data/models/paginated_mapper.dart';
import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/novel/data/models/novel_model.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_query.dart';

abstract interface class NovelRemoteDataSource {
  Future<Paginated<NovelModel>> fetchNovels(NovelQuery query);
}

class NovelRemoteDataSourceImpl implements NovelRemoteDataSource {
  const NovelRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<Paginated<NovelModel>> fetchNovels(NovelQuery query) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.novels,
        queryParameters: _queryParams(query),
      );

      return parsePaginated(res.data!, NovelModel.fromJson);
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load novels',
        statusCode: e.response?.statusCode,
      );
    }
  }

  Map<String, dynamic> _queryParams(NovelQuery q) {
    final params = <String, dynamic>{
      'page': q.page < 1 ? 1 : q.page,
      'limit': q.limit.clamp(1, 100),
      'sort_by': q.sortBy?.wire,
      'sort_order': q.sortOrder?.wire,
      'genre': q.genre,
      'novel_status': q.novelStatus,
      'q': q.q,
      'character_count_start': q.characterCountStart,
      'character_count_end': q.characterCountEnd,
      'source': q.source,
    };
    params.removeWhere(
      (_, v) => v == null || (v is String && v.trim().isEmpty),
    );
    return params;
  }
}
