import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/reader/domain/entities/chapter_summary.dart';
import 'package:novel_translator_mobile/features/reader/domain/repositories/reader_repository.dart';

class FetchChapters {
  const FetchChapters(this.repository);

  final ReaderRepository repository;

  Future<Paginated<ChapterSummary>> call(
    String novelId, {
    required int page,
    required int limit,
  }) => repository.fetchChapters(novelId, page: page, limit: limit);
}
