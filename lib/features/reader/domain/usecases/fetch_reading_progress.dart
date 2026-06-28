import 'package:novel_translator_mobile/features/reader/domain/entities/reading_progress.dart';
import 'package:novel_translator_mobile/features/reader/domain/repositories/reader_repository.dart';

class FetchReadingProgress {
  const FetchReadingProgress(this.repository);

  final ReaderRepository repository;

  Future<ReadingProgress?> call(String novelId) =>
      repository.fetchReadingProgress(novelId);
}
