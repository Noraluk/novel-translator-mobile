import 'package:novel_translator_mobile/features/novel/domain/repositories/novel_repository.dart';

class ToggleNovelFavorite {
  const ToggleNovelFavorite(this.repository);

  final NovelRepository repository;

  Future<void> call(String novelId) => repository.toggleFavorite(novelId);
}
