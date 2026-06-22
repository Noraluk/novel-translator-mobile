import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_query.dart';
import 'package:novel_translator_mobile/features/novel/domain/repositories/novel_repository.dart';

class FetchNovels {
  const FetchNovels(this.repository);

  final NovelRepository repository;

  Future<Paginated<Novel>> call([NovelQuery query = const NovelQuery()]) =>
      repository.fetchNovels(query);
}
