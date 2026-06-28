import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/reader/domain/entities/chapter_summary.dart';
import 'package:novel_translator_mobile/features/reader/domain/entities/reading_progress.dart';
import 'package:novel_translator_mobile/features/reader/domain/entities/reader_chapter.dart';

abstract interface class ReaderRepository {
  Future<ReaderChapter> fetchEpisode(String novelId, int episodeIndex);

  Future<Paginated<ChapterSummary>> fetchChapters(
    String novelId, {
    required int page,
    required int limit,
  });

  Future<ReadingProgress?> fetchReadingProgress(String novelId);

  Future<void> updateReadingProgress(
    String novelId,
    int episodeIndex, {
    int? paragraphIndex,
    double? scrollRatio,
  });

  Future<String> translateText(
    String novelId,
    int episodeIndex,
    String text, {
    required bool isRetry,
  });
}
