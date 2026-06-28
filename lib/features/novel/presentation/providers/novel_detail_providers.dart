import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/network/api_client.dart';
import 'package:novel_translator_mobile/features/novel/data/datasources/novel_remote_datasource.dart';
import 'package:novel_translator_mobile/features/novel/data/repositories/novel_repository_impl.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_detail.dart';
import 'package:novel_translator_mobile/features/novel/domain/repositories/novel_repository.dart';
import 'package:novel_translator_mobile/features/novel/domain/usecases/fetch_episodes.dart';
import 'package:novel_translator_mobile/features/novel/domain/usecases/fetch_novel_detail.dart';
import 'package:novel_translator_mobile/features/novel/domain/usecases/toggle_novel_favorite.dart';

final _novelRemoteDataSourceProvider = Provider<NovelRemoteDataSource>(
  (ref) => NovelRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final novelRepositoryProvider = Provider<NovelRepository>(
  (ref) => NovelRepositoryImpl(ref.watch(_novelRemoteDataSourceProvider)),
);

final fetchNovelDetailProvider = Provider(
  (ref) => FetchNovelDetail(ref.watch(novelRepositoryProvider)),
);

final fetchEpisodesProvider = Provider(
  (ref) => FetchEpisodes(ref.watch(novelRepositoryProvider)),
);

final toggleNovelFavoriteProvider = Provider(
  (ref) => ToggleNovelFavorite(ref.watch(novelRepositoryProvider)),
);

final novelDetailProvider = FutureProvider.autoDispose
    .family<NovelDetail, String>(
      (ref, novelId) => ref.watch(fetchNovelDetailProvider)(novelId),
    );
