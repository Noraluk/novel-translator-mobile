import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/features/translator/domain/entities/translation_language.dart';
import 'package:novel_translator_mobile/features/translator/presentation/providers/translator_providers.dart';

/// Drop-in replacement for [Text] that shows the original string normally, but
/// renders an on-device translation to Thai when [translateTitlesProvider] is
/// enabled. [sourceLanguage] is the API language code of the text (e.g. 'ja',
/// 'ko', 'zh'); unknown/empty values default to Japanese.
///
/// Lives in `shared/` so features can use it without importing the translator
/// feature's presentation directly (per the feature-boundary rule). While a
/// translation is in flight the original text is shown dimmed; on error it
/// falls back to the original so the UI never breaks.
class TranslatableText extends ConsumerWidget {
  const TranslatableText(
    this.text, {
    super.key,
    this.sourceLanguage,
    this.style,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final String? sourceLanguage;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  Widget _text(String value, {double opacity = 1}) => Opacity(
        opacity: opacity,
        child: Text(value, style: style, maxLines: maxLines, overflow: overflow),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(translateTitlesProvider);
    final from = TranslationLanguage.fromCode(sourceLanguage);
    // Already Thai → nothing to translate.
    if (!enabled || text.trim().isEmpty || from == TranslationLanguage.thai) {
      return _text(text);
    }

    return ref.watch(cachedTranslationProvider((text: text, from: from))).when(
          data: (thai) => _text(thai.isEmpty ? text : thai),
          loading: () => _text(text, opacity: 0.4),
          error: (_, _) => _text(text),
        );
  }
}
