import 'package:novel_translator_mobile/features/reader/domain/repositories/reader_repository.dart';

class TranslateChapterText {
  const TranslateChapterText(this.repository);

  final ReaderRepository repository;

  Future<String> call(String text) {
    if (text.trim().isEmpty) return Future.value('');
    return repository.translateText(text);
  }
}
