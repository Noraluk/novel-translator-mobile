import 'package:novel_translator_mobile/features/novel/domain/entities/novel_detail.dart';
import 'package:novel_translator_mobile/features/novel/domain/repositories/novel_repository.dart';

class FetchNovelDetail {
  const FetchNovelDetail(this.repository);

  final NovelRepository repository;

  Future<NovelDetail> call(String novelId) =>
      repository.fetchNovelDetail(novelId);
}
