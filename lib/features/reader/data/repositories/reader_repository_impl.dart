import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/reader/data/datasources/reader_remote_datasource.dart';
import 'package:novel_translator_mobile/features/reader/domain/entities/chapter_summary.dart';
import 'package:novel_translator_mobile/features/reader/domain/entities/reading_progress.dart';
import 'package:novel_translator_mobile/features/reader/domain/entities/reader_chapter.dart';
import 'package:novel_translator_mobile/features/reader/domain/repositories/reader_repository.dart';

class ReaderRepositoryImpl implements ReaderRepository {
  const ReaderRepositoryImpl(this._remote);
  final ReaderRemoteDataSource _remote;

  @override
  Future<ReaderChapter> fetchEpisode(String novelId, int episodeIndex) async {
    final model = await _remote.fetchEpisode(novelId, episodeIndex);
    return model.toEntity();
  }

  @override
  Future<Paginated<ChapterSummary>> fetchChapters(
    String novelId, {
    required int page,
    required int limit,
  }) => _remote.fetchChapters(novelId, page: page, limit: limit);

  @override
  Future<ReadingProgress?> fetchReadingProgress(String novelId) async {
    final model = await _remote.fetchReadingProgress(novelId);
    return model?.toEntity();
  }

  @override
  Future<void> updateReadingProgress(
    String novelId,
    int episodeIndex, {
    int? paragraphIndex,
    double? scrollRatio,
  }) => _remote.updateReadingProgress(
    novelId,
    episodeIndex,
    paragraphIndex: paragraphIndex,
    scrollRatio: scrollRatio,
  );

  @override
  Future<String> translateText(
    String novelId,
    int episodeIndex,
    String text, {
    required bool isRetry,
  }) => _remote.translateText(novelId, episodeIndex, text, isRetry: isRetry);
}
