import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:novel_translator_mobile/features/novel/domain/entities/novel.dart';

part 'novel_model.freezed.dart';
part 'novel_model.g.dart';

@freezed
abstract class NovelModel with _$NovelModel {
  const NovelModel._();

  const factory NovelModel({
    @JsonKey(name: 'novel_id') required String novelId,
    @JsonKey(name: 'novel_title') required String novelTitle,
    @JsonKey(name: 'novel_author') required String novelAuthor,
    @JsonKey(name: 'novel_source') required String novelSource,
    required String genre,
    @JsonKey(name: 'novel_status') required String novelStatus,
    @JsonKey(name: 'character_count') required int characterCount,
    @JsonKey(name: 'novel_cover_url') required String novelCoverUrl,
    @Default(<String>[]) List<String> tags,
    @Default('') String language,
    @Default('') String summary,
    @JsonKey(name: 'known_chapter_count') required int knownChapterCount,
    @JsonKey(name: 'last_updated_at') @Default('') String lastUpdatedAt,
  }) = _NovelModel;

  factory NovelModel.fromJson(Map<String, dynamic> json) =>
      _$NovelModelFromJson(json);

  Novel toEntity() => Novel(
    novelId: novelId,
    novelTitle: novelTitle,
    novelAuthor: novelAuthor,
    novelSource: novelSource,
    genre: genre,
    novelStatus: novelStatus,
    characterCount: characterCount,
    novelCoverUrl: novelCoverUrl,
    tags: tags,
    language: language,
    summary: summary,
    knownChapterCount: knownChapterCount,
    lastUpdatedAt: lastUpdatedAt,
  );
}
