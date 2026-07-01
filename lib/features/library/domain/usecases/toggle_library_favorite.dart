import 'package:novel_translator_mobile/features/library/domain/repositories/library_repository.dart';

class ToggleLibraryFavorite {
  const ToggleLibraryFavorite(this.repository);

  final LibraryRepository repository;

  Future<void> call(String novelId) => repository.toggleFavorite(novelId);
}
