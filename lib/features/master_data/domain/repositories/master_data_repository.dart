import 'package:novel_translator_mobile/features/master_data/domain/entities/genre.dart';
import 'package:novel_translator_mobile/features/master_data/domain/entities/novel_source.dart';
import 'package:novel_translator_mobile/features/master_data/domain/entities/novel_status.dart';

abstract interface class MasterDataRepository {
  Future<List<Genre>> fetchGenres();
  Future<List<NovelStatus>> fetchNovelStatuses();
  Future<List<NovelSource>> fetchNovelSources();
}
