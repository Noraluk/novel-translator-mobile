import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:novel_translator_mobile/features/novel/domain/entities/episode.dart';

part 'episode_model.freezed.dart';
part 'episode_model.g.dart';

Object? _readEpisodeDate(Map<dynamic, dynamic> json, String key) {
  const keys = [
    'created_at',
    'published_at',
    'episode_published_at',
    'source_published_at',
    'detected_at',
    'updated_at',
  ];

  for (final k in keys) {
    final value = json[k];
    if (value is String && value.trim().isNotEmpty) return value;
  }
  return null;
}

@freezed
abstract class EpisodeModel with _$EpisodeModel {
  const EpisodeModel._();

  const factory EpisodeModel({
    @Default(0) int index,
    @Default('') String name,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
    @JsonKey(name: 'created_at', readValue: _readEpisodeDate)
    @Default('')
    String createdAt,
  }) = _EpisodeModel;

  factory EpisodeModel.fromJson(Map<String, dynamic> json) =>
      _$EpisodeModelFromJson(json);

  Episode toEntity() => Episode(
    index: index,
    name: name,
    isRead: isRead,
    createdAt: createdAt,
  );
}
