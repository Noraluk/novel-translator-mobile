import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/novel/data/datasources/novel_remote_datasource.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/episode.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_detail.dart';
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

  @override
  Future<NovelDetail> fetchNovelDetail(String novelId) async {
    final model = await _remote.fetchNovelDetail(novelId);
    return model.toEntity();
  }

  @override
  Future<Paginated<Episode>> fetchEpisodes(String novelId, int page) async {
    final paginatedModels = await _remote.fetchEpisodes(novelId, page);
    return paginatedModels.map((model) => model.toEntity());
  }

  @override
  Future<void> toggleFavorite(String novelId) =>
      _remote.toggleFavorite(novelId);

  @override
  Future<void> addNovel({required String source, required String url}) =>
      _remote.addNovel(source: source, url: url);
}
