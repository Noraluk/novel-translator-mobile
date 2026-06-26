import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/episode.dart';
import 'package:novel_translator_mobile/features/novel/domain/repositories/novel_repository.dart';

class FetchEpisodes {
  const FetchEpisodes(this.repository);

  final NovelRepository repository;

  Future<Paginated<Episode>> call(String novelId, {int page = 1}) =>
      repository.fetchEpisodes(novelId, page);
}
