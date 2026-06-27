import 'package:novel_translator_mobile/features/reader/domain/repositories/reader_repository.dart';

class UpdateReadingProgress {
  const UpdateReadingProgress(this.repository);

  final ReaderRepository repository;

  Future<void> call(
    String novelId,
    int episodeIndex, {
    int? paragraphIndex,
    double? scrollRatio,
  }) => repository.updateReadingProgress(
    novelId,
    episodeIndex,
    paragraphIndex: paragraphIndex,
    scrollRatio: scrollRatio,
  );
}
