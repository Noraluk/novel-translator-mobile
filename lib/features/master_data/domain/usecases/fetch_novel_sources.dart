import 'package:novel_translator_mobile/features/master_data/domain/entities/novel_source.dart';
import 'package:novel_translator_mobile/features/master_data/domain/repositories/master_data_repository.dart';

class FetchNovelSources {
  const FetchNovelSources(this.repository);

  final MasterDataRepository repository;

  Future<List<NovelSource>> call() => repository.fetchNovelSources();
}
