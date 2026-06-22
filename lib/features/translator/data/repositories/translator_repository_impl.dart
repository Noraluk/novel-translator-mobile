import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/translator/data/datasources/mlkit_translator_datasource.dart';
import 'package:novel_translator_mobile/features/translator/domain/entities/translation_language.dart';
import 'package:novel_translator_mobile/features/translator/domain/repositories/translator_repository.dart';

class TranslatorRepositoryImpl implements TranslatorRepository {
  const TranslatorRepositoryImpl(this._dataSource);

  final MlKitTranslatorDataSource _dataSource;

  @override
  Future<bool> isModelDownloaded(TranslationLanguage language) =>
      _dataSource.isModelDownloaded(language);

  @override
  Future<void> downloadModel(
    TranslationLanguage language, {
    bool requireWifi = true,
  }) async {
    try {
      await _dataSource.downloadModel(language, requireWifi: requireWifi);
    } catch (e) {
      throw TranslationException(
        'Failed to download the ${language.name} model: $e',
      );
    }
  }

  @override
  Future<void> deleteModel(TranslationLanguage language) async {
    try {
      await _dataSource.deleteModel(language);
    } catch (e) {
      throw TranslationException(
        'Failed to delete the ${language.name} model: $e',
      );
    }
  }

  @override
  Future<String> translate(
    String text, {
    required TranslationLanguage from,
    required TranslationLanguage to,
  }) async {
    try {
      return await _dataSource.translate(text, from: from, to: to);
    } catch (e) {
      throw TranslationException('Translation failed: $e');
    }
  }
}
