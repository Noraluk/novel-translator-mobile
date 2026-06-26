import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:novel_translator_mobile/features/novel/domain/entities/episode.dart';

part 'episode_model.freezed.dart';
part 'episode_model.g.dart';

@freezed
abstract class EpisodeModel with _$EpisodeModel {
  const EpisodeModel._();

  const factory EpisodeModel({
    @Default(0) int index,
    @Default('') String name,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
  }) = _EpisodeModel;

  factory EpisodeModel.fromJson(Map<String, dynamic> json) =>
      _$EpisodeModelFromJson(json);

  Episode toEntity() => Episode(index: index, name: name, isRead: isRead);
}
