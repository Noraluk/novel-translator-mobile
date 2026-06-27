import 'package:novel_translator_mobile/features/reader/domain/entities/reader_chapter.dart';
import 'package:novel_translator_mobile/features/reader/domain/repositories/reader_repository.dart';

class FetchEpisodeContent {
  const FetchEpisodeContent(this.repository);

  final ReaderRepository repository;

  Future<ReaderChapter> call(String novelId, int episodeIndex) =>
      repository.fetchEpisode(novelId, episodeIndex);
}
