import 'package:freezed_annotation/freezed_annotation.dart';

part 'novel_query.freezed.dart';

/// Field the result list is sorted by. [wire] is the value sent to the API.
enum NovelSortBy {
  lastUpdatedAt('last_updated_at'),
  publishedAt('published_at'),
  title('title'),
  stars('stars'),
  chapterCount('chapter_count'),
  characterCount('character_count');

  const NovelSortBy(this.wire);
  final String wire;
}

enum NovelSortOrder {
  asc('asc'),
  desc('desc');

  const NovelSortOrder(this.wire);
  final String wire;
}

/// All query parameters for `GET /novels`, as a single immutable value object.
///
/// Pure domain — knows nothing about JSON/snake_case wire names. The data layer
/// is responsible for turning this into the request's query map.
@freezed
abstract class NovelQuery with _$NovelQuery {
  const factory NovelQuery({
    @Default(1) int page,
    @Default(20) int limit,
    NovelSortBy? sortBy,
    NovelSortOrder? sortOrder,
    String? genre,
    String? novelStatus,
    String? q,
    int? wordCountStart,
    int? wordCountEnd,
    String? source,
  }) = _NovelQuery;
}
