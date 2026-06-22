import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/features/translator/presentation/providers/translator_providers.dart';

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
