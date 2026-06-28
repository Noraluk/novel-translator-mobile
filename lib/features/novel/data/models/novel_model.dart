import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:novel_translator_mobile/features/novel/domain/entities/novel.dart';

part 'novel_model.freezed.dart';
part 'novel_model.g.dart';

bool _boolFromJson(Object? value) =>
    value == true || (value is String && value.toLowerCase() == 'true');

@freezed
abstract class NovelModel with _$NovelModel {
  const NovelModel._();

  const factory NovelModel({
    @JsonKey(name: '_id') required String novelId,
    @JsonKey(name: 'title') required String novelTitle,
    @JsonKey(name: 'author_name') required String novelAuthor,
    @JsonKey(name: 'novel_source') required String novelSource,
    required String genre,
    @JsonKey(name: 'novel_status') required String novelStatus,
    @JsonKey(name: 'character_count') required int characterCount,
    @JsonKey(name: 'novel_cover_url') required String novelCoverUrl,
    @Default(<String>[]) List<String> tags,
    @Default('') String language,
    @Default('') String summary,
    @JsonKey(name: 'episode_count') required int knownChapterCount,
    @JsonKey(name: 'last_content_updated_at') @Default('') String lastUpdatedAt,
    @JsonKey(name: 'is_favourite', fromJson: _boolFromJson)
    @Default(false)
    bool isFavourite,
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
    isFavourite: isFavourite,
  );
}
