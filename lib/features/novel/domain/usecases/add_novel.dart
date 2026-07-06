import 'package:novel_translator_mobile/features/novel/domain/repositories/novel_repository.dart';

class AddNovel {
  const AddNovel(this.repository);

  final NovelRepository repository;

  Future<void> call({required String source, required String url}) =>
      repository.addNovel(source: source, url: url);
}
