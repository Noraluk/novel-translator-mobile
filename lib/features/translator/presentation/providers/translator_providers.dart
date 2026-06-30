import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/network/api_client.dart';
import 'package:novel_translator_mobile/features/translator/data/datasources/gemini_usage_remote_datasource.dart';
import 'package:novel_translator_mobile/features/translator/data/datasources/mlkit_translator_datasource.dart';
import 'package:novel_translator_mobile/features/translator/data/repositories/gemini_usage_repository_impl.dart';
import 'package:novel_translator_mobile/features/translator/data/repositories/translator_repository_impl.dart';
import 'package:novel_translator_mobile/features/translator/domain/entities/gemini_usage.dart';
import 'package:novel_translator_mobile/features/translator/domain/entities/translation_language.dart';
import 'package:novel_translator_mobile/features/translator/domain/repositories/gemini_usage_repository.dart';
import 'package:novel_translator_mobile/features/translator/domain/repositories/translator_repository.dart';
import 'package:novel_translator_mobile/features/translator/domain/usecases/fetch_gemini_usage.dart';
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

final translationModelsReadyProvider = FutureProvider<void>(
  (ref) => ref.watch(prepareTranslationModelsProvider)(),
);

class TranslateTitlesNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
  void toggle() => state = !state;
}

final translateTitlesProvider = NotifierProvider<TranslateTitlesNotifier, bool>(
  TranslateTitlesNotifier.new,
);

final modelsReadyForProvider = FutureProvider.family<void, TranslationLanguage>(
  (ref, from) => ref.read(prepareTranslationModelsProvider)(
    from: from,
    to: TranslationLanguage.thai,
  ),
);

typedef TranslationRequest = ({String text, TranslationLanguage from});

final cachedTranslationProvider =
    FutureProvider.family<String, TranslationRequest>((ref, req) async {
      await ref.watch(modelsReadyForProvider(req.from).future);
      return ref.read(translateTextProvider)(req.text, from: req.from);
    });

final _geminiUsageRemoteDataSourceProvider =
    Provider<GeminiUsageRemoteDataSource>(
      (ref) => GeminiUsageRemoteDataSource(ref.watch(dioProvider)),
    );

final geminiUsageRepositoryProvider = Provider<GeminiUsageRepository>(
  (ref) => GeminiUsageRepositoryImpl(
    ref.watch(_geminiUsageRemoteDataSourceProvider),
  ),
);

final fetchGeminiUsageProvider = Provider(
  (ref) => FetchGeminiUsage(ref.watch(geminiUsageRepositoryProvider)),
);

final geminiUsageProvider = FutureProvider.autoDispose<GeminiUsage>(
  (ref) => ref.watch(fetchGeminiUsageProvider)(),
);
