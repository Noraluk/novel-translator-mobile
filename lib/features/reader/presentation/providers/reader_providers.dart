import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/network/api_client.dart';
import 'package:novel_translator_mobile/features/reader/data/datasources/reader_remote_datasource.dart';
import 'package:novel_translator_mobile/features/reader/data/repositories/reader_repository_impl.dart';
import 'package:novel_translator_mobile/features/reader/domain/entities/reading_progress.dart';
import 'package:novel_translator_mobile/features/reader/domain/entities/reader_chapter.dart';
import 'package:novel_translator_mobile/features/reader/domain/repositories/reader_repository.dart';
import 'package:novel_translator_mobile/features/reader/domain/usecases/fetch_chapters.dart';
import 'package:novel_translator_mobile/features/reader/domain/usecases/fetch_episode_content.dart';
import 'package:novel_translator_mobile/features/reader/domain/usecases/fetch_reading_progress.dart';
import 'package:novel_translator_mobile/features/reader/domain/usecases/update_reading_progress.dart';
import 'package:novel_translator_mobile/features/reader/domain/usecases/translate_chapter_text.dart';

final _readerRemoteDataSourceProvider = Provider<ReaderRemoteDataSource>(
  (ref) => ReaderRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final readerRepositoryProvider = Provider<ReaderRepository>(
  (ref) => ReaderRepositoryImpl(ref.watch(_readerRemoteDataSourceProvider)),
);

final fetchEpisodeContentProvider = Provider(
  (ref) => FetchEpisodeContent(ref.watch(readerRepositoryProvider)),
);

final fetchChaptersProvider = Provider(
  (ref) => FetchChapters(ref.watch(readerRepositoryProvider)),
);

final fetchReadingProgressProvider = Provider(
  (ref) => FetchReadingProgress(ref.watch(readerRepositoryProvider)),
);

final updateReadingProgressProvider = Provider(
  (ref) => UpdateReadingProgress(ref.watch(readerRepositoryProvider)),
);

final translateChapterTextProvider = Provider(
  (ref) => TranslateChapterText(ref.watch(readerRepositoryProvider)),
);

typedef EpisodeContentRef = ({String novelId, int episodeIndex});

final episodeContentProvider = FutureProvider.autoDispose
    .family<ReaderChapter, EpisodeContentRef>(
      (ref, arg) =>
          ref.watch(fetchEpisodeContentProvider)(arg.novelId, arg.episodeIndex),
    );

final readingProgressProvider = FutureProvider.autoDispose
    .family<ReadingProgress?, String>(
      (ref, novelId) => ref.watch(fetchReadingProgressProvider)(novelId),
    );
