import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/features/translator/data/datasources/mlkit_translator_datasource.dart';
import 'package:novel_translator_mobile/features/translator/data/repositories/translator_repository_impl.dart';
import 'package:novel_translator_mobile/features/translator/domain/entities/translation_language.dart';
import 'package:novel_translator_mobile/features/translator/domain/repositories/translator_repository.dart';
import 'package:novel_translator_mobile/features/translator/domain/usecases/prepare_translation_models.dart';
import 'package:novel_translator_mobile/features/translator/domain/usecases/translate_text.dart';

final _mlKitTranslatorDataSourceProvider = Provider<MlKitTranslatorDataSource>((
  ref,
) {
  final dataSource = MlKitTranslatorDataSource();
  ref.onDispose(dataSource.dispose);
  return dataSource;
});

final translatorRepositoryProvider = Provider<TranslatorRepository>(
  (ref) =>
      TranslatorRepositoryImpl(ref.watch(_mlKitTranslatorDataSourceProvider)),
);

final translateTextProvider = Provider<TranslateText>(
  (ref) => TranslateText(ref.watch(translatorRepositoryProvider)),
);

final prepareTranslationModelsProvider = Provider<PrepareTranslationModels>(
  (ref) => PrepareTranslationModels(ref.watch(translatorRepositoryProvider)),
);

/// Resolves once the Japanese + Thai on-device models are downloaded and the
/// translator is ready to use. The first run may take a while (downloads
/// ~30 MB per language); subsequent runs resolve instantly.
final translationModelsReadyProvider = FutureProvider<void>(
  (ref) => ref.watch(prepareTranslationModelsProvider)(),
);

/// UI toggle: whether lists (e.g. browse titles) should render Japanese text
/// translated to Thai. Off by default.
class TranslateTitlesNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
  void toggle() => state = !state;
}

final translateTitlesProvider =
    NotifierProvider<TranslateTitlesNotifier, bool>(
      TranslateTitlesNotifier.new,
    );

/// Resolves once the model for [from] (and Thai) is downloaded. A family so
/// concurrent callers for the same source language share one download instead
/// of each kicking off its own.
final modelsReadyForProvider = FutureProvider.family<void, TranslationLanguage>(
  (ref, from) => ref.read(prepareTranslationModelsProvider)(
    from: from,
    to: TranslationLanguage.thai,
  ),
);

/// Translates a single string [({text, from})]→Thai, cached per unique
/// (text, source-language) pair for the session — so a title that scrolls off
/// and back doesn't re-translate, repeated strings share one result, and the
/// same text in different source languages stays separate. Ensures the source
/// model is downloaded first.
typedef TranslationRequest = ({String text, TranslationLanguage from});

final cachedTranslationProvider =
    FutureProvider.family<String, TranslationRequest>((ref, req) async {
      await ref.watch(modelsReadyForProvider(req.from).future);
      return ref.read(translateTextProvider)(req.text, from: req.from);
    });
