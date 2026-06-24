import 'package:freezed_annotation/freezed_annotation.dart';

part 'novel_query.freezed.dart';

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
    int? characterCountStart,
    int? characterCountEnd,
    String? source,
  }) = _NovelQuery;
}
