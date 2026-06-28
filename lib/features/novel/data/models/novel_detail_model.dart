import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:novel_translator_mobile/features/novel/domain/entities/novel_detail.dart';

part 'novel_detail_model.freezed.dart';
part 'novel_detail_model.g.dart';

bool _boolFromJson(Object? value) =>
    value == true || (value is String && value.toLowerCase() == 'true');

@freezed
abstract class NovelDetailModel with _$NovelDetailModel {
  const NovelDetailModel._();

  const factory NovelDetailModel({
    @JsonKey(name: 'id') required String novelId,
    @JsonKey(name: 'title') required String novelTitle,
    @JsonKey(name: 'author') required String novelAuthor,
    @JsonKey(name: 'source') required String novelSource,
    required String genre,
    @JsonKey(name: 'novel_cover_url') required String novelCoverUrl,
    @Default(<String>[]) List<String> tags,
    @Default('') String summary,
    @JsonKey(name: 'episode_count') @Default(0) int episodeCount,
    @JsonKey(name: 'read_episode_count') @Default(0) int readEpisodeCount,
    @JsonKey(name: 'popularity_score') @Default(0) int popularityScore,
    @JsonKey(name: 'novel_status') @Default('') String novelStatus,
    double? stars,
    @Default('') String language,
    @JsonKey(name: 'last_episode_index') int? lastEpisodeIndex,
    @JsonKey(name: 'last_episode_name') @Default('') String lastEpisodeName,
    @JsonKey(name: 'paragraph_index') int? paragraphIndex,
    @JsonKey(name: 'scroll_ratio') double? scrollRatio,
    @JsonKey(name: 'is_favourite', fromJson: _boolFromJson)
    @Default(false)
    bool isFavourite,
  }) = _NovelDetailModel;

  factory NovelDetailModel.fromJson(Map<String, dynamic> json) =>
      _$NovelDetailModelFromJson(json);

  NovelDetail toEntity() => NovelDetail(
    novelId: novelId,
    novelTitle: novelTitle,
    novelAuthor: novelAuthor,
    novelSource: novelSource,
    genre: genre,
    novelCoverUrl: novelCoverUrl,
    tags: tags,
    summary: summary,
    episodeCount: episodeCount,
    readEpisodeCount: readEpisodeCount,
    popularityScore: popularityScore,
    novelStatus: novelStatus,
    stars: stars,
    language: language,
    lastEpisodeIndex: lastEpisodeIndex,
    lastEpisodeName: lastEpisodeName,
    paragraphIndex: paragraphIndex,
    scrollRatio: scrollRatio,
    isFavourite: isFavourite,
  );
}
