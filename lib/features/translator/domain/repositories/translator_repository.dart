import 'package:novel_translator_mobile/features/translator/domain/entities/translation_language.dart';

/// On-device translation contract.
///
/// Translation runs fully offline once the language models are downloaded.
/// ML Kit has no direct Japanese↔Thai model — it pivots through English
/// internally, so both the source and target language models must be present.
abstract interface class TranslatorRepository {
  /// Whether the on-device model for [language] is already downloaded.
  Future<bool> isModelDownloaded(TranslationLanguage language);

  /// Downloads the on-device model for [language] if not already present.
  ///
  /// When [requireWifi] is true the download is deferred until the device is
  /// on an unmetered connection.
  Future<void> downloadModel(
    TranslationLanguage language, {
    bool requireWifi = true,
  });

  /// Removes the downloaded model for [language] to reclaim storage.
  Future<void> deleteModel(TranslationLanguage language);

  /// Translates [text] from [from] to [to]. Models for both languages must
  /// already be downloaded, otherwise throws a `TranslationException`.
  Future<String> translate(
    String text, {
    required TranslationLanguage from,
    required TranslationLanguage to,
  });
}
