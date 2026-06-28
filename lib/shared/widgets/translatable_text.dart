import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/permissions/app_capability.dart';
import 'package:novel_translator_mobile/core/permissions/permission_providers.dart';
import 'package:novel_translator_mobile/features/translator/domain/entities/translation_language.dart';
import 'package:novel_translator_mobile/features/translator/presentation/providers/translator_providers.dart';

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
    final canUseTranslation = ref
        .watch(permissionPolicyProvider)
        .can(AppCapability.useTranslation);
    final enabled = ref.watch(translateTitlesProvider);
    final from = TranslationLanguage.fromCode(sourceLanguage);
    if (!canUseTranslation ||
        !enabled ||
        text.trim().isEmpty ||
        from == TranslationLanguage.thai) {
      return _text(text);
    }

    return ref
        .watch(cachedTranslationProvider((text: text, from: from)))
        .when(
          data: (thai) => _text(thai.isEmpty ? text : thai),
          loading: () => _text(text, opacity: 0.4),
          error: (_, _) => _text(text),
        );
  }
}
