import 'package:dio/dio.dart';
import 'package:novel_translator_mobile/core/constants/api_endpoints.dart';
import 'package:novel_translator_mobile/core/data/models/paginated_mapper.dart';
import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/novel/data/models/episode_model.dart';
import 'package:novel_translator_mobile/features/novel/data/models/novel_detail_model.dart';
import 'package:novel_translator_mobile/features/novel/data/models/novel_model.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_query.dart';

abstract interface class NovelRemoteDataSource {
  Future<Paginated<NovelModel>> fetchNovels(NovelQuery query);
  Future<NovelDetailModel> fetchNovelDetail(String novelId);
  Future<Paginated<EpisodeModel>> fetchEpisodes(String novelId, int page);
  Future<void> toggleFavorite(String novelId);
  Future<void> addNovel({required String source, required String url});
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

  @override
  Future<NovelDetailModel> fetchNovelDetail(String novelId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.novelDetail(novelId),
      );

      return NovelDetailModel.fromJson(res.data!);
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load novel',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<Paginated<EpisodeModel>> fetchEpisodes(
    String novelId,
    int page,
  ) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.novelEpisodes(novelId),
        queryParameters: {'page': page < 1 ? 1 : page},
      );

      return parsePaginated(res.data!, EpisodeModel.fromJson);
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load episodes',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> toggleFavorite(String novelId) async {
    try {
      await _dio.post<void>(ApiEndpoints.toggleNovelFavorite(novelId));
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to update favorite',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> addNovel({required String source, required String url}) async {
    try {
      await _dio.post<void>(
        ApiEndpoints.createNovel,
        data: {'source': source, 'url': url},
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      final error = data is Map && data['error'] is Map
          ? data['error'] as Map
          : null;
      throw NetworkException(
        (error?['message'] as String?) ?? e.message ?? 'Failed to add novel',
        statusCode: e.response?.statusCode,
        code: error?['code'] as String?,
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
