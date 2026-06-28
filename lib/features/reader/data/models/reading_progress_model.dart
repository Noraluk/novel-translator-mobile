import 'package:novel_translator_mobile/features/reader/domain/entities/reading_progress.dart';

class ReadingProgressModel {
  const ReadingProgressModel({
    required this.episodeIndex,
    required this.episodeName,
    required this.paragraphIndex,
    required this.scrollRatio,
  });

  final int episodeIndex;
  final String episodeName;
  final int? paragraphIndex;
  final double? scrollRatio;

  factory ReadingProgressModel.fromJson(Map<String, dynamic> json) {
    return ReadingProgressModel(
      episodeIndex:
          (json['last_episode_index'] as num?)?.toInt() ??
          (json['episode_index'] as num?)?.toInt() ??
          0,
      episodeName:
          json['last_episode_name'] as String? ??
          json['episode_name'] as String? ??
          '',
      paragraphIndex: (json['paragraph_index'] as num?)?.toInt(),
      scrollRatio: (json['scroll_ratio'] as num?)?.toDouble(),
    );
  }

  ReadingProgress toEntity() => ReadingProgress(
    episodeIndex: episodeIndex,
    episodeName: episodeName,
    paragraphIndex: paragraphIndex,
    scrollRatio: scrollRatio,
  );
}
