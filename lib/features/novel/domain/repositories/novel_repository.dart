import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_query.dart';

abstract interface class NovelRepository {
  Future<Paginated<Novel>> fetchNovels(NovelQuery query);
}
