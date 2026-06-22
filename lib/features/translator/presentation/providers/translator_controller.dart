import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/features/translator/presentation/providers/translator_providers.dart';

/// Drives a single Japanese → Thai translation.
///
/// [build] waits for the on-device models to be ready, so a consumer watching
/// this controller sees `AsyncLoading` during the initial model download.
/// After that, [translate] surfaces the result (or error) through the same
/// [AsyncValue]; `state.value` holds the latest translated text (null = none).
class TranslatorController extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    await ref.watch(translationModelsReadyProvider.future);
    return null;
  }

  Future<void> translate(String text) async {
    state = const AsyncLoading<String?>();
    state = await AsyncValue.guard(
      () => ref.read(translateTextProvider)(text),
    );
  }

  void clear() => state = const AsyncData<String?>(null);
}

final translatorControllerProvider =
    AsyncNotifierProvider<TranslatorController, String?>(
      TranslatorController.new,
    );
