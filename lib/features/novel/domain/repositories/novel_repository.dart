import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/episode.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_detail.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_query.dart';

abstract interface class NovelRepository {
  Future<Paginated<Novel>> fetchNovels(NovelQuery query);
  Future<NovelDetail> fetchNovelDetail(String novelId);
  Future<Paginated<Episode>> fetchEpisodes(String novelId, int page);
  Future<void> toggleFavorite(String novelId);

  /// Requests the backend to add (crawl) a novel from an external [source]
  /// (e.g. `kakuyomu`) at the given [url]. Throws [AppException] on failure.
  Future<void> addNovel({required String source, required String url});
}
