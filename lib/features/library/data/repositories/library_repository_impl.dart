import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/library/data/datasources/library_remote_datasource.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_novel.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_query.dart';
import 'package:novel_translator_mobile/features/library/domain/repositories/library_repository.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  const LibraryRepositoryImpl(this._remote);
  final LibraryRemoteDataSource _remote;

  @override
  Future<Paginated<LibraryNovel>> fetchFollowing(LibraryQuery query) async {
    final paginatedModels = await _remote.fetchFollowing(query);
    return paginatedModels.map((model) => model.toEntity());
  }

  @override
  Future<void> toggleFavorite(String novelId) =>
      _remote.toggleFavorite(novelId);
}
