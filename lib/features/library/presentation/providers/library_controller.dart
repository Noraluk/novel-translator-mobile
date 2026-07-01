import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_novel.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_query.dart';
import 'package:novel_translator_mobile/features/library/presentation/providers/library_providers.dart';

class LibraryController extends AsyncNotifier<Paginated<LibraryNovel>> {
  LibraryQuery _query = const LibraryQuery();

  LibraryQuery get query => _query;

  @override
  Future<Paginated<LibraryNovel>> build() => _fetch(const LibraryQuery());

  Future<Paginated<LibraryNovel>> _fetch(LibraryQuery query) async {
    _query = query;
    final result = await ref.read(fetchFollowingNovelsProvider)(query);

    if (query.page <= 1) return result;

    final previous = state.value?.items ?? const <LibraryNovel>[];
    return Paginated(
      items: [...previous, ...result.items],
      page: result.page,
    );
  }

  Future<void> _applyQuery(LibraryQuery query) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(query.copyWith(page: 1)));
  }

  Future<void> setStatus(LibraryStatus status) {
    if (status == _query.status) return Future.value();
    return _applyQuery(_query.copyWith(status: status));
  }

  Future<void> search(String? q) => _applyQuery(_query.copyWith(q: q));

  Future<void> refresh() => _applyQuery(_query.copyWith(page: 1));

  bool _loadingMore = false;

  Future<void> loadMore() async {
    final current = state.value;
    if (_loadingMore || current == null || !current.page.hasNext) return;

    _loadingMore = true;
    final next = _query.copyWith(page: current.page.page + 1);
    state = await AsyncValue.guard(() => _fetch(next));
    _loadingMore = false;
  }

  Future<void> toggleFavorite(String novelId) async {
    final current = state.value;
    if (current == null) return;

    Paginated<LibraryNovel> flip(Paginated<LibraryNovel> page) => Paginated(
      items: [
        for (final novel in page.items)
          novel.novelId == novelId
              ? novel.copyWith(isFavourite: !novel.isFavourite)
              : novel,
      ],
      page: page.page,
    );

    state = AsyncData(flip(current));
    try {
      await ref.read(toggleLibraryFavoriteProvider)(novelId);
      // The favourites count chip may have changed.
      ref.invalidate(libraryStatusCountProvider(LibraryStatus.favourite));
    } catch (_) {
      final latest = state.value;
      if (latest != null) state = AsyncData(flip(latest));
      rethrow;
    }
  }
}

final libraryControllerProvider =
    AsyncNotifierProvider<LibraryController, Paginated<LibraryNovel>>(
      LibraryController.new,
    );
