import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/network/api_client.dart';
import 'package:novel_translator_mobile/features/master_data/data/datasources/master_data_remote_datasource.dart';
import 'package:novel_translator_mobile/features/master_data/data/repositories/master_data_repository_impl.dart';
import 'package:novel_translator_mobile/features/master_data/domain/entities/novel_source.dart';
import 'package:novel_translator_mobile/features/master_data/domain/entities/novel_status.dart';
import 'package:novel_translator_mobile/features/master_data/domain/repositories/master_data_repository.dart';
import 'package:novel_translator_mobile/features/master_data/domain/entities/genre.dart';
import 'package:novel_translator_mobile/features/master_data/domain/usecases/fetch_genres.dart';
import 'package:novel_translator_mobile/features/master_data/domain/usecases/fetch_novel_sources.dart';
import 'package:novel_translator_mobile/features/master_data/domain/usecases/fetch_novel_statuses.dart';
import 'package:novel_translator_mobile/features/novel/data/datasources/novel_remote_datasource.dart';
import 'package:novel_translator_mobile/features/novel/data/repositories/novel_repository_impl.dart';
import 'package:novel_translator_mobile/features/novel/domain/repositories/novel_repository.dart';
import 'package:novel_translator_mobile/features/novel/domain/usecases/add_novel.dart';
import 'package:novel_translator_mobile/features/novel/domain/usecases/fetch_novels.dart';
import 'package:novel_translator_mobile/features/novel/domain/usecases/toggle_novel_favorite.dart';

final _novelRemoteDataSourceProvider = Provider<NovelRemoteDataSource>(
  (ref) => NovelRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final novelDataSourceProvider = Provider<NovelRepository>(
  (ref) => NovelRepositoryImpl(ref.watch(_novelRemoteDataSourceProvider)),
);

final _masterDataRemoteDataSourceProvider =
    Provider<MasterDataRemoteDataSource>(
      (ref) => MasterDataRemoteDatasourceImpl(ref.watch(dioProvider)),
    );

final masterDataDataSourceProvider = Provider<MasterDataRepository>(
  (ref) =>
      MasterDataRepositoryImpl(ref.watch(_masterDataRemoteDataSourceProvider)),
);

final fetchNovelsProvider = Provider(
  (ref) => FetchNovels(ref.watch(novelDataSourceProvider)),
);

final toggleNovelFavoriteProvider = Provider(
  (ref) => ToggleNovelFavorite(ref.watch(novelDataSourceProvider)),
);

final addNovelProvider = Provider(
  (ref) => AddNovel(ref.watch(novelDataSourceProvider)),
);

final fetchGenresProvider = Provider(
  (ref) => FetchGenres(ref.watch(masterDataDataSourceProvider)),
);

final fetchNovelStatusesProvider = Provider(
  (ref) => FetchNovelStatuses(ref.watch(masterDataDataSourceProvider)),
);

final fetchNovelSourcesProvider = Provider(
  (ref) => FetchNovelSources(ref.watch(masterDataDataSourceProvider)),
);

final genresProvider = FutureProvider<List<Genre>>(
  (ref) => ref.watch(fetchGenresProvider)(),
);

final novelStatusesProvider = FutureProvider<List<NovelStatus>>(
  (ref) => ref.watch(fetchNovelStatusesProvider)(),
);

final novelSourcesProvider = FutureProvider<List<NovelSource>>(
  (ref) => ref.watch(fetchNovelSourcesProvider)(),
);
