import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/network/api_client.dart';
import 'package:novel_translator_mobile/features/home/data/datasources/home_remote_datasource.dart';
import 'package:novel_translator_mobile/features/home/domain/entities/home_feed.dart';

final homeRemoteDataSourceProvider = Provider<HomeRemoteDataSource>(
  (ref) => HomeRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final continueReadingProvider = FutureProvider<ContinueReadingItem?>(
  (ref) => ref.watch(homeRemoteDataSourceProvider).fetchContinueReading(),
);

final newChaptersProvider = FutureProvider<NewChaptersFeed>(
  (ref) => ref.watch(homeRemoteDataSourceProvider).fetchNewChapters(),
);

typedef NewChaptersArchive = ({
  NewChaptersFeed today,
  NewChaptersFeed yesterday,
});

final newChaptersArchiveProvider =
    FutureProvider.autoDispose<NewChaptersArchive>((ref) async {
      final remote = ref.watch(homeRemoteDataSourceProvider);
      final nowThai = DateTime.now().toUtc().add(const Duration(hours: 7));
      final today = _dateString(nowThai);
      final yesterday = _dateString(nowThai.subtract(const Duration(days: 1)));
      final results = await Future.wait([
        remote.fetchNewChapters(page: 1, limit: 50, date: today),
        remote.fetchNewChapters(page: 1, limit: 50, date: yesterday),
      ]);

      return (today: results[0], yesterday: results[1]);
    });

final recentlyAddedProvider = FutureProvider<RecentlyAddedFeed>(
  (ref) => ref.watch(homeRemoteDataSourceProvider).fetchRecentlyAdded(),
);

/// Paginated feed for the full "Recently added" screen — loads more as the
/// user scrolls.
class RecentlyAddedPageState {
  const RecentlyAddedPageState({
    this.items = const [],
    this.page = 0,
    this.total = 0,
    this.isLoadingMore = false,
    this.hasMore = true,
  });

  final List<RecentlyAddedNovel> items;
  final int page;
  final int total;
  final bool isLoadingMore;
  final bool hasMore;

  RecentlyAddedPageState copyWith({
    List<RecentlyAddedNovel>? items,
    int? page,
    int? total,
    bool? isLoadingMore,
    bool? hasMore,
  }) {
    return RecentlyAddedPageState(
      items: items ?? this.items,
      page: page ?? this.page,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class RecentlyAddedNotifier extends AsyncNotifier<RecentlyAddedPageState> {
  static const _limit = 12;

  bool _loadingMore = false;

  @override
  Future<RecentlyAddedPageState> build() => _fetchFirstPage();

  Future<RecentlyAddedPageState> _fetchFirstPage() async {
    final feed = await ref
        .read(homeRemoteDataSourceProvider)
        .fetchRecentlyAdded(page: 1, limit: _limit);
    return RecentlyAddedPageState(
      items: feed.items,
      page: 1,
      total: feed.totalCrawledNovels,
      hasMore: feed.items.length >= _limit,
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_fetchFirstPage);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (_loadingMore ||
        current == null ||
        current.isLoadingMore ||
        !current.hasMore) {
      return;
    }

    _loadingMore = true;
    state = AsyncValue.data(current.copyWith(isLoadingMore: true));
    try {
      final nextPage = current.page + 1;
      final feed = await ref
          .read(homeRemoteDataSourceProvider)
          .fetchRecentlyAdded(page: nextPage, limit: _limit);
      state = AsyncValue.data(
        current.copyWith(
          items: [...current.items, ...feed.items],
          page: nextPage,
          isLoadingMore: false,
          hasMore: feed.items.length >= _limit,
        ),
      );
    } catch (_) {
      // Keep what we have; stop the spinner so the user can retry by scrolling.
      state = AsyncValue.data(current.copyWith(isLoadingMore: false));
    } finally {
      _loadingMore = false;
    }
  }
}

final recentlyAddedPaginatedProvider =
    AsyncNotifierProvider.autoDispose<
      RecentlyAddedNotifier,
      RecentlyAddedPageState
    >(RecentlyAddedNotifier.new);

String _dateString(DateTime value) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${value.year}-${two(value.month)}-${two(value.day)}';
}
