import 'package:novel_translator_mobile/features/translator/domain/entities/translation_language.dart';
import 'package:novel_translator_mobile/features/translator/domain/repositories/translator_repository.dart';

/// Ensures the on-device models needed for a [from] → [to] translation are
/// downloaded. Because ML Kit pivots through English, the models for both the
/// source and target language must be present before translating.
///
/// Idempotent: languages whose model is already downloaded are skipped.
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
