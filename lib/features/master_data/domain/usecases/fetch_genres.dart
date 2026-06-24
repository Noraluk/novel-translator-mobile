import 'package:novel_translator_mobile/features/master_data/domain/entities/genre.dart';
import 'package:novel_translator_mobile/features/master_data/domain/repositories/master_data_repository.dart';

class FetchGenres {
  const FetchGenres(this.repository);

  final MasterDataRepository repository;

  Future<List<Genre>> call() => repository.fetchGenres();
}
