import 'package:novel_translator_mobile/features/translator/domain/entities/translation_language.dart';
import 'package:novel_translator_mobile/features/translator/domain/repositories/translator_repository.dart';

class PrepareTranslationModels {
  const PrepareTranslationModels(this.repository);

  final TranslatorRepository repository;

  Future<void> call({
    TranslationLanguage from = TranslationLanguage.japanese,
    TranslationLanguage to = TranslationLanguage.thai,
    bool requireWifi = true,
  }) async {
    for (final language in {from, to}) {
      if (await repository.isModelDownloaded(language)) continue;
      await repository.downloadModel(language, requireWifi: requireWifi);
    }
  }
}
