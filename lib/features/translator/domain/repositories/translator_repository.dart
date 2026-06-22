import 'package:novel_translator_mobile/features/translator/domain/entities/translation_language.dart';

abstract interface class TranslatorRepository {
  Future<bool> isModelDownloaded(TranslationLanguage language);

  Future<void> downloadModel(
    TranslationLanguage language, {
    bool requireWifi = true,
  });

  Future<void> deleteModel(TranslationLanguage language);

  Future<String> translate(
    String text, {
    required TranslationLanguage from,
    required TranslationLanguage to,
  });
}
