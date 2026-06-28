import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';
import 'package:novel_translator_mobile/features/browse/providers/browse_provider.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_query.dart';

class BrowseController extends AsyncNotifier<Paginated<Novel>> {
  NovelQuery _query = const NovelQuery(sortBy: NovelSortBy.lastUpdatedAt);

  NovelQuery get query => _query;

  @override
  Future<Paginated<Novel>> build() =>
      _fetch(const NovelQuery(sortBy: NovelSortBy.lastUpdatedAt));

  Future<Paginated<Novel>> _fetch(NovelQuery query) async {
    _query = query;
    final result = await ref.read(fetchNovelsProvider)(query);

    if (query.page <= 1) return result;

    final previous = state.value?.items ?? const <Novel>[];
    return Paginated(items: [...previous, ...result.items], page: result.page);
  }

  Future<void> applyQuery(NovelQuery query) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(query.copyWith(page: 1)));
  }

  Future<void> search(String? q) => applyQuery(_query.copyWith(q: q));

  Future<void> setSort(NovelSortBy? by, [NovelSortOrder? order]) =>
      applyQuery(_query.copyWith(sortBy: by, sortOrder: order));

  Future<void> setGenre(String? genre) =>
      applyQuery(_query.copyWith(genre: genre));

  Future<void> setNovelStatus(String? status) =>
      applyQuery(_query.copyWith(novelStatus: status));

  Future<void> setSource(String? source) =>
      applyQuery(_query.copyWith(source: source));

  Future<void> setWordCountRange(int? start, int? end) => applyQuery(
    _query.copyWith(characterCountStart: start, characterCountEnd: end),
  );

  bool _loadingMore = false;

  Future<void> loadMore() async {
    final current = state.value;
    if (_loadingMore || current == null || !current.page.hasNext) return;

    _loadingMore = true;
    final next = _query.copyWith(page: current.page.page + 1);
    state = await AsyncValue.guard(() => _fetch(next));
    _loadingMore = false;
  }

  Future<void> refresh() => applyQuery(_query.copyWith(page: 1));

  Future<void> toggleFavorite(String novelId) async {
    final current = state.value;
    if (current == null) return;

    Paginated<Novel> flip(Paginated<Novel> page) => Paginated(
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
      await ref.read(toggleNovelFavoriteProvider)(novelId);
    } catch (_) {
      final latest = state.value;
      if (latest != null) state = AsyncData(flip(latest));
      rethrow;
    }
  }
}

final browseControllerProvider =
    AsyncNotifierProvider<BrowseController, Paginated<Novel>>(
      BrowseController.new,
    );
