import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/features/browse/providers/browse_controller.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/browse_list.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/browse_result_bar.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/browse_search.dart';
import 'package:novel_translator_mobile/shared/widgets/app_bottom_nav.dart';
import 'package:novel_translator_mobile/shared/widgets/app_screen.dart';
import 'package:novel_translator_mobile/shared/widgets/translate_on_double_tap.dart';

/// Groups an integer with thousands separators (e.g. 11301 -> "11,301").
String _formatCount(int n) {
  final s = n.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i != 0 && (s.length - i) % 3 == 0) buffer.write(',');
    buffer.write(s[i]);
  }
  return buffer.toString();
}

class BrowseScreen extends ConsumerStatefulWidget {
  const BrowseScreen({super.key});

  @override
  ConsumerState<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends ConsumerState<BrowseScreen> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(browseControllerProvider.notifier).search(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(browseControllerProvider);
    final controller = ref.read(browseControllerProvider.notifier);

    return AppScreen(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BrowseSearch(onChanged: _onSearchChanged),
                const SizedBox(height: 16),
                BrowseResultBar(
                  count: state.maybeWhen(
                    data: (page) => _formatCount(page.page.total),
                    orElse: () => '—',
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                16,
                0,
                16,
                16 + AppBottomNav.clearance,
              ),
              // Double-tap anywhere in the list to toggle Japanese↔Thai.
              child: TranslateOnDoubleTap(
                child: state.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => _ErrorView(
                    message: '$error',
                    onRetry: controller.refresh,
                  ),
                  data: (page) => BrowseList(
                    novels: page.items,
                    hasMore: page.page.hasNext,
                    onEndReached: controller.loadMore,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 40, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
