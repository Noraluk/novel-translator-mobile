import 'package:novel_translator_mobile/features/master_data/data/datasources/master_data_remote_datasource.dart';
import 'package:novel_translator_mobile/features/master_data/domain/entities/genre.dart';
import 'package:novel_translator_mobile/features/master_data/domain/entities/novel_source.dart';
import 'package:novel_translator_mobile/features/master_data/domain/entities/novel_status.dart';
import 'package:novel_translator_mobile/features/master_data/domain/repositories/master_data_repository.dart';

class MasterDataRepositoryImpl implements MasterDataRepository {
  const MasterDataRepositoryImpl(this._remote);

  final MasterDataRemoteDataSource _remote;

  @override
  Future<List<Genre>> fetchGenres() async {
    final genres = await _remote.fetchGenres();
    return genres.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<NovelStatus>> fetchNovelStatuses() async {
    final novelStatuses = await _remote.fetchNovelStatuses();
    return novelStatuses.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<NovelSource>> fetchNovelSources() async {
    final novelSources = await _remote.fetchNovelSources();
    return novelSources.map((model) => model.toEntity()).toList();
  }
}
