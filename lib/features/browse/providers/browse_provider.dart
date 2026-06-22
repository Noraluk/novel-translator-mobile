import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/network/api_client.dart';
import 'package:novel_translator_mobile/features/novel/data/datasources/novel_remote_datasource.dart';
import 'package:novel_translator_mobile/features/novel/data/repositories/novel_repository_impl.dart';
import 'package:novel_translator_mobile/features/novel/domain/repositories/novel_repository.dart';
import 'package:novel_translator_mobile/features/novel/domain/usecases/fetch_novels.dart';

final _novelRemoteDataSourceProvider = Provider<NovelRemoteDataSource>(
  (ref) => NovelRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final novelDataSourceProvider = Provider<NovelRepository>(
  (ref) => NovelRepositoryImpl(ref.watch(_novelRemoteDataSourceProvider)),
);

final fetchNovelsProvider = Provider(
  (ref) => FetchNovels(ref.watch(novelDataSourceProvider)),
);
