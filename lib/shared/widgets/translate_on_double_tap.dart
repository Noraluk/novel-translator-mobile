import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/features/translator/presentation/providers/translator_providers.dart';

/// Wraps [child] so a double-tap toggles Japanese↔Thai translation of any
/// [TranslatableText] inside it. Double-tap again to flip back.
///
/// Lives in `shared/` so features stay decoupled from the translator feature.
/// Uses translucent hit-testing so the child still receives scrolls and single
/// taps normally.
class TranslateOnDoubleTap extends ConsumerWidget {
  const TranslateOnDoubleTap({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onDoubleTap: () => ref.read(translateTitlesProvider.notifier).toggle(),
      child: child,
    );
  }
}
