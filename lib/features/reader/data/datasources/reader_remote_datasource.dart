import 'package:dio/dio.dart';
import 'package:novel_translator_mobile/core/constants/api_endpoints.dart';
import 'package:novel_translator_mobile/core/data/models/paginated_mapper.dart';
import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/reader/data/models/reading_progress_model.dart';
import 'package:novel_translator_mobile/features/reader/data/models/reader_chapter_model.dart';
import 'package:novel_translator_mobile/features/reader/domain/entities/chapter_summary.dart';

abstract interface class ReaderRemoteDataSource {
  Future<ReaderChapterModel> fetchEpisode(String novelId, int episodeIndex);

  Future<Paginated<ChapterSummary>> fetchChapters(
    String novelId, {
    required int page,
    required int limit,
  });

  Future<ReadingProgressModel?> fetchReadingProgress(String novelId);

  Future<void> updateReadingProgress(
    String novelId,
    int episodeIndex, {
    int? paragraphIndex,
    double? scrollRatio,
  });

  Future<String> translateText(
    String novelId,
    int episodeIndex,
    String text, {
    required bool isRetry,
  });
}

class ReaderRemoteDataSourceImpl implements ReaderRemoteDataSource {
  const ReaderRemoteDataSourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<ReaderChapterModel> fetchEpisode(
    String novelId,
    int episodeIndex,
  ) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.novelEpisode(novelId, episodeIndex),
      );

      return ReaderChapterModel.fromJson(res.data!);
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load chapter',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<Paginated<ChapterSummary>> fetchChapters(
    String novelId, {
    required int page,
    required int limit,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.novelEpisodes(novelId),
        queryParameters: {'page': page < 1 ? 1 : page, 'limit': limit},
      );

      return parsePaginated(res.data!, _chapterFromJson);
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load chapters',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<ReadingProgressModel?> fetchReadingProgress(String novelId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.readingProgress(novelId),
      );

      return ReadingProgressModel.fromJson(res.data!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404 &&
          _errorCode(e) == 'reading_progress_not_found') {
        return null;
      }

      throw NetworkException(
        e.message ?? 'Failed to load reading progress',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<void> updateReadingProgress(
    String novelId,
    int episodeIndex, {
    int? paragraphIndex,
    double? scrollRatio,
  }) async {
    final data = <String, dynamic>{'episode_index': episodeIndex};
    if (paragraphIndex != null) data['paragraph_index'] = paragraphIndex;
    if (scrollRatio != null) data['scroll_ratio'] = scrollRatio;

    try {
      await _dio.put<void>(ApiEndpoints.readingProgress(novelId), data: data);
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to update reading progress',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<String> translateText(
    String novelId,
    int episodeIndex,
    String text, {
    required bool isRetry,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.novelEpisodeTranslate(novelId, episodeIndex),
        data: {'text': text, 'is_retry': isRetry},
      );
      return res.data?['translated_text'] as String? ?? '';
    } on DioException catch (e) {
      if (e.response?.statusCode == 429 &&
          _errorCode(e) == 'translation_usage_exceeded') {
        throw NetworkException(
          'translation usage exceeded',
          statusCode: e.response?.statusCode,
        );
      }

      throw NetworkException(
        e.message ?? 'Failed to translate chapter',
        statusCode: e.response?.statusCode,
      );
    }
  }

  ChapterSummary _chapterFromJson(Map<String, dynamic> json) => ChapterSummary(
    index: (json['index'] as num?)?.toInt() ?? 0,
    name: json['name'] as String? ?? '',
    isRead: json['is_read'] as bool? ?? false,
  );

  String? _errorCode(DioException e) {
    final data = e.response?.data;
    if (data is! Map<String, dynamic>) return null;
    final error = data['error'];
    if (error is! Map<String, dynamic>) return null;
    return error['code'] as String?;
  }
}
