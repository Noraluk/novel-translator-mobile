import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:novel_translator_mobile/features/translator/domain/entities/translation_language.dart';

class MlKitTranslatorDataSource {
  final OnDeviceTranslatorModelManager _modelManager =
      OnDeviceTranslatorModelManager();

  final Map<String, OnDeviceTranslator> _translators = {};

  Future<bool> isModelDownloaded(TranslationLanguage language) =>
      _modelManager.isModelDownloaded(_toMlKit(language).bcpCode);

  Future<void> downloadModel(
    TranslationLanguage language, {
    bool requireWifi = true,
  }) =>
      _modelManager.downloadModel(
        _toMlKit(language).bcpCode,
        isWifiRequired: requireWifi,
      );

  Future<void> deleteModel(TranslationLanguage language) =>
      _modelManager.deleteModel(_toMlKit(language).bcpCode);

  Future<String> translate(
    String text, {
    required TranslationLanguage from,
    required TranslationLanguage to,
  }) =>
      _translatorFor(from, to).translateText(text);

  OnDeviceTranslator _translatorFor(
    TranslationLanguage from,
    TranslationLanguage to,
  ) {
    final key = '${from.name}_${to.name}';
    return _translators[key] ??= OnDeviceTranslator(
      sourceLanguage: _toMlKit(from),
      targetLanguage: _toMlKit(to),
    );
  }

  Future<void> dispose() async {
    for (final translator in _translators.values) {
      await translator.close();
    }
    _translators.clear();
  }

  TranslateLanguage _toMlKit(TranslationLanguage language) => switch (language) {
        TranslationLanguage.japanese => TranslateLanguage.japanese,
        TranslationLanguage.korean => TranslateLanguage.korean,
        TranslationLanguage.chinese => TranslateLanguage.chinese,
        TranslationLanguage.thai => TranslateLanguage.thai,
      };
}
