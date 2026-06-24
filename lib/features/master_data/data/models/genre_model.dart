import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:novel_translator_mobile/features/master_data/domain/entities/genre.dart';

part 'genre_model.freezed.dart';
part 'genre_model.g.dart';

@freezed
abstract class GenreModel with _$GenreModel {
  const GenreModel._();

  const factory GenreModel({
    @JsonKey(name: 'label') required String label,
    @JsonKey(name: 'value') required String value,
  }) = _GenreModel;

  factory GenreModel.fromJson(Map<String, dynamic> json) =>
      _$GenreModelFromJson(json);

  Genre toEntity() => Genre(label: label, value: value);
}
