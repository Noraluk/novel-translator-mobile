import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:novel_translator_mobile/features/master_data/domain/entities/novel_status.dart';

part 'novel_status_model.freezed.dart';
part 'novel_status_model.g.dart';

@freezed
abstract class NovelStatusModel with _$NovelStatusModel {
  const NovelStatusModel._();

  const factory NovelStatusModel({
    @JsonKey(name: 'label') required String label,
    @JsonKey(name: 'value') required String value,
    @JsonKey(name: 'color') required String color,
  }) = _NovelStatusModel;

  factory NovelStatusModel.fromJson(Map<String, dynamic> json) =>
      _$NovelStatusModelFromJson(json);

  NovelStatus toEntity() =>
      NovelStatus(label: label, value: value, color: color);
}
