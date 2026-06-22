import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/novel/data/datasources/novel_remote_datasource.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_query.dart';
import 'package:novel_translator_mobile/features/novel/domain/repositories/novel_repository.dart';

class NovelRepositoryImpl implements NovelRepository {
  const NovelRepositoryImpl(this._remote);
  final NovelRemoteDataSource _remote;

  @override
  Future<Paginated<Novel>> fetchNovels(NovelQuery query) async {
    final paginatedModels = await _remote.fetchNovels(query);
    return paginatedModels.map((model) => model.toEntity());
  }
}
