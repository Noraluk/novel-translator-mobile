import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:novel_translator_mobile/features/reader/domain/entities/reader_chapter.dart';

part 'reader_chapter_model.freezed.dart';
part 'reader_chapter_model.g.dart';

@freezed
abstract class ReaderChapterModel with _$ReaderChapterModel {
  const ReaderChapterModel._();

  const factory ReaderChapterModel({
    @JsonKey(name: 'novel_id') @Default('') String novelId,
    @JsonKey(name: 'episode_index') @Default(0) int episodeIndex,
    @Default('') String name,
    @Default('') String content,
    @Default(<String>[]) List<String> paragraphs,
  }) = _ReaderChapterModel;

  factory ReaderChapterModel.fromJson(Map<String, dynamic> json) =>
      _$ReaderChapterModelFromJson(json);

  ReaderChapter toEntity() {
    final lines = paragraphs.isNotEmpty ? paragraphs : content.split('\n');
    return ReaderChapter(
      episodeIndex: episodeIndex,
      name: name,
      paragraphs: [
        for (final line in lines)
          if (line.trim().isNotEmpty) line.trim(),
      ],
    );
  }
}
