import 'package:novel_translator_mobile/features/translator/domain/entities/translation_language.dart';
import 'package:novel_translator_mobile/features/translator/domain/repositories/translator_repository.dart';

/// Translates a single piece of text. Defaults to Japanese → Thai, the primary
/// flow for this app, but stays generic for reuse.
class TranslateText {
  const TranslateText(this.repository);

  final TranslatorRepository repository;

  Future<String> call(
    String text, {
    TranslationLanguage from = TranslationLanguage.japanese,
    TranslationLanguage to = TranslationLanguage.thai,
  }) {
    if (text.trim().isEmpty) return Future.value('');
    return repository.translate(text, from: from, to: to);
  }
}
