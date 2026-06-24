import 'package:novel_translator_mobile/features/master_data/domain/entities/novel_status.dart';
import 'package:novel_translator_mobile/features/master_data/domain/repositories/master_data_repository.dart';

class FetchNovelStatuses {
  const FetchNovelStatuses(this.repository);

  final MasterDataRepository repository;

  Future<List<NovelStatus>> call() => repository.fetchNovelStatuses();
}
