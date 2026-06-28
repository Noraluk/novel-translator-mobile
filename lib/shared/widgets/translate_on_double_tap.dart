import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/permissions/app_capability.dart';
import 'package:novel_translator_mobile/core/permissions/permission_providers.dart';
import 'package:novel_translator_mobile/features/translator/presentation/providers/translator_providers.dart';

class TranslateOnDoubleTap extends ConsumerWidget {
  const TranslateOnDoubleTap({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canUseTranslation = ref
        .watch(permissionPolicyProvider)
        .can(AppCapability.useTranslation);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onDoubleTap: canUseTranslation
          ? () => ref.read(translateTitlesProvider.notifier).toggle()
          : null,
      child: child,
    );
  }
}
