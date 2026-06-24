import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:novel_translator_mobile/features/master_data/domain/entities/novel_source.dart';

part 'novel_source_model.freezed.dart';
part 'novel_source_model.g.dart';

@freezed
abstract class NovelSourceModel with _$NovelSourceModel {
  const NovelSourceModel._();

  const factory NovelSourceModel({
    @JsonKey(name: 'label') required String label,
    @JsonKey(name: 'value') required String value,
  }) = _NovelSourceModel;

  factory NovelSourceModel.fromJson(Map<String, dynamic> json) =>
      _$NovelSourceModelFromJson(json);

  NovelSource toEntity() => NovelSource(label: label, value: value);
}
