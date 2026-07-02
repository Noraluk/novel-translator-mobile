import 'package:dio/dio.dart';
import 'package:novel_translator_mobile/core/constants/api_endpoints.dart';
import 'package:novel_translator_mobile/core/data/models/paginated_mapper.dart';
import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/library/data/models/following_novel_model.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_query.dart';

abstract interface class LibraryRemoteDataSource {
  Future<Paginated<FollowingNovelModel>> fetchFollowing(LibraryQuery query);
  Future<void> toggleFavorite(String novelId);
}

class LibraryRemoteDataSourceImpl implements LibraryRemoteDataSource {
  const LibraryRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<Paginated<FollowingNovelModel>> fetchFollowing(
    LibraryQuery query,
  ) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.followingNovels,
        queryParameters: _queryParams(query),
      );

      return parsePaginated(res.data!, FollowingNovelModel.fromJson);
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load your library',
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

  Map<String, dynamic> _queryParams(LibraryQuery q) {
    final params = <String, dynamic>{
      'page': q.page < 1 ? 1 : q.page,
      'limit': q.limit.clamp(1, 100),
      'status': q.status.wire,
      'q': q.q,
    };
    params.removeWhere(
      (_, v) => v == null || (v is String && v.trim().isEmpty),
    );
    return params;
  }
}
