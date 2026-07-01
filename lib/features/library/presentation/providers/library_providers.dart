import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/network/api_client.dart';
import 'package:novel_translator_mobile/features/library/data/datasources/library_remote_datasource.dart';
import 'package:novel_translator_mobile/features/library/data/repositories/library_repository_impl.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_query.dart';
import 'package:novel_translator_mobile/features/library/domain/repositories/library_repository.dart';
import 'package:novel_translator_mobile/features/library/domain/usecases/fetch_following_novels.dart';
import 'package:novel_translator_mobile/features/library/domain/usecases/toggle_library_favorite.dart';

final _libraryRemoteDataSourceProvider = Provider<LibraryRemoteDataSource>(
  (ref) => LibraryRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final libraryRepositoryProvider = Provider<LibraryRepository>(
  (ref) => LibraryRepositoryImpl(ref.watch(_libraryRemoteDataSourceProvider)),
);

final fetchFollowingNovelsProvider = Provider(
  (ref) => FetchFollowingNovels(ref.watch(libraryRepositoryProvider)),
);

final toggleLibraryFavoriteProvider = Provider(
  (ref) => ToggleLibraryFavorite(ref.watch(libraryRepositoryProvider)),
);

/// Total number of followed novels for a given status, used to badge the
/// filter chips. Fetched with `limit: 1` — we only care about
/// `pagination.total`, not the items.
final libraryStatusCountProvider = FutureProvider.autoDispose
    .family<int, LibraryStatus>((ref, status) async {
      final page = await ref.watch(fetchFollowingNovelsProvider)(
        LibraryQuery(status: status, limit: 1),
      );
      return page.page.total;
    });
