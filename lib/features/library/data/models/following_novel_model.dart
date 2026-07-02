import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:novel_translator_mobile/features/library/domain/entities/library_novel.dart';

part 'following_novel_model.freezed.dart';
part 'following_novel_model.g.dart';

bool _boolFromJson(Object? value) =>
    value == true || (value is String && value.toLowerCase() == 'true');

@freezed
abstract class FollowingNovelModel with _$FollowingNovelModel {
  const FollowingNovelModel._();

  const factory FollowingNovelModel({
    @JsonKey(name: '_id') required String novelId,
    required String title,
    @JsonKey(name: 'author_name') @Default('') String authorName,
    @JsonKey(name: 'novel_source') @Default('') String novelSource,
    @Default('') String genre,
    @JsonKey(name: 'novel_cover_url') @Default('') String novelCoverUrl,
    @Default('') String language,
    @JsonKey(name: 'character_count') @Default(0) int characterCount,
    @JsonKey(name: 'current_episode_index') int? currentEpisodeIndex,
    @JsonKey(name: 'current_episode_name')
    @Default('')
    String currentEpisodeName,
    @JsonKey(name: 'episode_count') @Default(0) int episodeCount,
    @JsonKey(name: 'novel_status') @Default('') String novelStatus,
    @JsonKey(name: 'library_status') @Default('') String libraryStatus,
    @JsonKey(name: 'is_favourite', fromJson: _boolFromJson)
    @Default(false)
    bool isFavourite,
    @JsonKey(name: 'last_read_at') @Default('') String lastReadAt,
    @JsonKey(name: 'last_content_updated_at')
    @Default('')
    String lastContentUpdatedAt,
    @JsonKey(name: 'reading_progress_percent') double? readingProgressPercent,
  }) = _FollowingNovelModel;

  factory FollowingNovelModel.fromJson(Map<String, dynamic> json) =>
      _$FollowingNovelModelFromJson(json);

  LibraryNovel toEntity() => LibraryNovel(
    novelId: novelId,
    title: title,
    authorName: authorName,
    novelSource: novelSource,
    genre: genre,
    novelCoverUrl: novelCoverUrl,
    language: language,
    characterCount: characterCount,
    currentEpisodeIndex: currentEpisodeIndex,
    currentEpisodeName: currentEpisodeName,
    episodeCount: episodeCount,
    novelStatus: novelStatus,
    libraryStatus: libraryStatus,
    isFavourite: isFavourite,
    lastReadAt: lastReadAt,
    lastContentUpdatedAt: lastContentUpdatedAt,
    readingProgressPercent: readingProgressPercent,
  );
}
