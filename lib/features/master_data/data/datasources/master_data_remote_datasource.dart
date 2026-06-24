import 'package:dio/dio.dart';
import 'package:novel_translator_mobile/core/constants/api_endpoints.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/master_data/data/models/genre_model.dart';
import 'package:novel_translator_mobile/features/master_data/data/models/novel_source_model.dart';
import 'package:novel_translator_mobile/features/master_data/data/models/novel_status_model.dart';

abstract interface class MasterDataRemoteDataSource {
  Future<List<GenreModel>> fetchGenres();
  Future<List<NovelStatusModel>> fetchNovelStatuses();
  Future<List<NovelSourceModel>> fetchNovelSources();
}

class MasterDataRemoteDatasourceImpl implements MasterDataRemoteDataSource {
  const MasterDataRemoteDatasourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<List<GenreModel>> fetchGenres() async {
    try {
      final res = await _dio.get<List<dynamic>>(ApiEndpoints.genres);
      return (res.data ?? [])
          .map((e) => GenreModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load genres',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<NovelStatusModel>> fetchNovelStatuses() async {
    try {
      final res = await _dio.get<List<dynamic>>(ApiEndpoints.novelStatuses);
      return (res.data ?? [])
          .map((e) => NovelStatusModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load novel statuses',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<NovelSourceModel>> fetchNovelSources() async {
    try {
      final res = await _dio.get<List<dynamic>>(ApiEndpoints.novelSources);
      return (res.data ?? [])
          .map((e) => NovelSourceModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load novel sources',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
