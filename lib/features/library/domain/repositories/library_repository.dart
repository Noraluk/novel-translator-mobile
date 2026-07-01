import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_novel.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_query.dart';

abstract interface class LibraryRepository {
  Future<Paginated<LibraryNovel>> fetchFollowing(LibraryQuery query);
  Future<void> toggleFavorite(String novelId);
}
