import 'package:dio/dio.dart';
import 'package:novel_translator_mobile/core/constants/api_endpoints.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/home/domain/entities/home_feed.dart';

abstract interface class HomeRemoteDataSource {
  Future<ContinueReadingItem?> fetchContinueReading();
  Future<NewChaptersFeed> fetchNewChapters({
    int page = 1,
    int limit = 3,
    String? date,
  });
  Future<RecentlyAddedFeed> fetchRecentlyAdded({int page = 1, int limit = 8});
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  const HomeRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<ContinueReadingItem?> fetchContinueReading() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.continueReading,
      );
      final json = res.data ?? const {};
      if (json['has_continue_reading'] != true || json['item'] == null) {
        return null;
      }
      return _continueReadingFromJson(json['item'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load continue reading',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<NewChaptersFeed> fetchNewChapters({
    int page = 1,
    int limit = 3,
    String? date,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.followingNewChapters,
        queryParameters: {
          'page': page < 1 ? 1 : page,
          'limit': limit.clamp(1, 100),
          'date': date ?? _today(),
          'unread_only': false,
        },
      );
      return _newChaptersFromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load new chapters',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<RecentlyAddedFeed> fetchRecentlyAdded({
    int page = 1,
    int limit = 8,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.crawledToday,
        queryParameters: {
          'page': page < 1 ? 1 : page,
          'limit': limit.clamp(1, 100),
        },
      );
      return _recentlyAddedFromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw NetworkException(
        e.message ?? 'Failed to load recently added novels',
        statusCode: e.response?.statusCode,
      );
    }
  }
}

ContinueReadingItem _continueReadingFromJson(Map<String, dynamic> json) =>
    ContinueReadingItem(
      continueChapterLabel: json['continue_chapter_label'] as String? ?? '',
      continueEpisodeIndex:
          (json['continue_episode_index'] as num?)?.toInt() ?? 0,
      continueEpisodeName: json['continue_episode_name'] as String? ?? '',
      lastReadAt: json['last_read_at'] as String? ?? '',
      nextEpisodeIndex: (json['next_episode_index'] as num?)?.toInt(),
      nextEpisodeName: json['next_episode_name'] as String? ?? '',
      novelCoverUrl: _string(json, const [
        'novel_cover_url',
        'cover_url',
        'cover',
        'image_url',
      ]),
      novelId: json['novel_id'] as String? ?? '',
      novelTitle: json['novel_title'] as String? ?? '',
      paragraphIndex: (json['paragraph_index'] as num?)?.toInt(),
      readingProgressPercent: (json['reading_progress_percent'] as num?)
          ?.toDouble(),
      scrollRatio: (json['scroll_ratio'] as num?)?.toDouble(),
      source: json['source'] as String? ?? '',
      status: json['status'] as String? ?? '',
    );

NewChaptersFeed _newChaptersFromJson(Map<String, dynamic> json) {
  final items = (json['items'] as List<dynamic>? ?? const [])
      .map((e) => _newChapterNovelFromJson(e as Map<String, dynamic>))
      .toList();
  return NewChaptersFeed(
    date: json['date'] as String? ?? '',
    hasNewChapters: json['has_new_chapters'] as bool? ?? items.isNotEmpty,
    items: items,
    totalNewChapters: (json['total_new_chapters'] as num?)?.toInt() ?? 0,
    totalNovelsWithNewChapters:
        (json['total_novels_with_new_chapters'] as num?)?.toInt() ??
        items.length,
  );
}

NewChapterNovel _newChapterNovelFromJson(Map<String, dynamic> json) =>
    NewChapterNovel(
      latestChapter: _latestChapterFromJson(
        json['latest_chapter'] as Map<String, dynamic>? ?? const {},
      ),
      chapters: _newChapterListFromJson(json),
      newChapterCount: (json['new_chapter_count'] as num?)?.toInt() ?? 0,
      novelCoverUrl: _string(json, const [
        'novel_cover_url',
        'cover_url',
        'cover',
        'image_url',
      ]),
      novelId: json['novel_id'] as String? ?? '',
      novelTitle: json['novel_title'] as String? ?? '',
      source: json['source'] as String? ?? '',
      unreadNewChapterCount:
          (json['unread_new_chapter_count'] as num?)?.toInt() ?? 0,
    );

List<LatestChapter> _newChapterListFromJson(Map<String, dynamic> json) {
  final raw =
      json['new_chapters'] as List<dynamic>? ??
      json['chapters'] as List<dynamic>? ??
      json['latest_chapters'] as List<dynamic>?;

  final chapters = (raw ?? const [])
      .whereType<Map<String, dynamic>>()
      .map(_latestChapterFromJson)
      .toList();

  if (chapters.isNotEmpty) return chapters;

  final latest = json['latest_chapter'] as Map<String, dynamic>?;
  if (latest == null || latest.isEmpty) return const [];
  return [_latestChapterFromJson(latest)];
}

LatestChapter _latestChapterFromJson(Map<String, dynamic> json) =>
    LatestChapter(
      chapterIndex: (json['chapter_index'] as num?)?.toInt() ?? 0,
      chapterLabel: json['chapter_label'] as String? ?? '',
      chapterNumber: (json['chapter_number'] as num?)?.toInt() ?? 0,
      chapterTitle: json['chapter_title'] as String? ?? '',
      detectedAt: json['detected_at'] as String? ?? '',
      isRead: json['is_read'] as bool? ?? false,
    );

RecentlyAddedFeed _recentlyAddedFromJson(Map<String, dynamic> json) {
  final items = (json['items'] as List<dynamic>? ?? const [])
      .map((e) => _recentlyAddedNovelFromJson(e as Map<String, dynamic>))
      .toList();
  return RecentlyAddedFeed(
    date: json['date'] as String? ?? '',
    hasCrawledNovels: json['has_crawled_novels'] as bool? ?? items.isNotEmpty,
    items: items,
    totalCrawledNovels:
        (json['total_crawled_novels'] as num?)?.toInt() ?? items.length,
  );
}

RecentlyAddedNovel _recentlyAddedNovelFromJson(Map<String, dynamic> json) =>
    RecentlyAddedNovel(
      novelId: json['_id'] as String? ?? '',
      authorName: json['author_name'] as String? ?? '',
      characterCount: (json['character_count'] as num?)?.toInt() ?? 0,
      crawledAt: json['crawled_at'] as String? ?? '',
      episodeCount: (json['episode_count'] as num?)?.toInt() ?? 0,
      genre: json['genre'] as String? ?? '',
      isFavourite: json['is_favourite'] as bool? ?? false,
      language: json['language'] as String? ?? '',
      lastContentUpdatedAt: json['last_content_updated_at'] as String? ?? '',
      novelCoverUrl: _string(json, const [
        'novel_cover_url',
        'cover_url',
        'cover',
        'image_url',
      ]),
      novelSource: json['novel_source'] as String? ?? '',
      novelStatus: json['novel_status'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      title: json['title'] as String? ?? '',
    );

String _today() {
  final now = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${now.year}-${two(now.month)}-${two(now.day)}';
}

String _string(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) return value;
  }
  return '';
}
