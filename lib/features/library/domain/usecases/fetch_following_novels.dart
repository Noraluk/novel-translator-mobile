import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_novel.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_query.dart';
import 'package:novel_translator_mobile/features/library/domain/repositories/library_repository.dart';

class FetchFollowingNovels {
  const FetchFollowingNovels(this.repository);

  final LibraryRepository repository;

  Future<Paginated<LibraryNovel>> call([
    LibraryQuery query = const LibraryQuery(),
  ]) => repository.fetchFollowing(query);
}
