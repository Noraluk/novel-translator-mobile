import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/add_novel_dialog.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/add_novel_success_dialog.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/browse_filter_sheet.dart';
import 'package:novel_translator_mobile/features/browse/providers/browse_controller.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel_query.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/browse_list.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/browse_list_skeleton.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/browse_result_bar.dart';
import 'package:novel_translator_mobile/features/browse/presentation/widgets/browse_search.dart';
import 'package:novel_translator_mobile/shared/widgets/app_bottom_nav.dart';
import 'package:novel_translator_mobile/shared/widgets/app_screen.dart';
import 'package:novel_translator_mobile/shared/widgets/translate_on_double_tap.dart';

String _formatCount(int n) {
  final s = n.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i != 0 && (s.length - i) % 3 == 0) buffer.write(',');
    buffer.write(s[i]);
  }
  return buffer.toString();
}

int _activeFilterCount(NovelQuery q) {
  var count = 0;
  if (q.genre != null) count++;
  if (q.novelStatus != null) count++;
  if (q.source != null) count++;
  if (q.characterCountStart != null || q.characterCountEnd != null) count++;
  return count;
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

  Future<void> _onAddNovel() async {
    final added = await AddNovelDialog.show(context);
    if (!added || !mounted) return;

    // Surface the pending crawl in the list and confirm to the user.
    await ref.read(browseControllerProvider.notifier).refresh();
    if (!mounted) return;

    await AddNovelSuccessDialog.show(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(browseControllerProvider);
    final controller = ref.read(browseControllerProvider.notifier);
    final filterCount = _activeFilterCount(controller.query);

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
                BrowseSearch(
                  onChanged: _onSearchChanged,
                  onFilter: () => BrowseFilterSheet.show(context),
                  onAdd: _onAddNovel,
                  activeFilterCount: filterCount,
                ),
                const SizedBox(height: 16),
                BrowseResultBar(
                  count: state.maybeWhen(
                    data: (page) => _formatCount(page.page.total),
                    orElse: () => '',
                  ),
                  sortBy: controller.query.sortBy,
                  sortOrder: controller.query.sortOrder,
                  onSortSelected: (by) => controller.setSort(
                    by,
                    controller.query.sortOrder ?? NovelSortOrder.desc,
                  ),
                  onToggleOrder: () => controller.setSort(
                    controller.query.sortBy,
                    (controller.query.sortOrder ?? NovelSortOrder.desc) ==
                            NovelSortOrder.asc
                        ? NovelSortOrder.desc
                        : NovelSortOrder.asc,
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
                AppBottomNav.clearance - 20,
              ),
              child: TranslateOnDoubleTap(
                child: state.when(
                  loading: () => const BrowseListSkeleton(),
                  error: (error, _) => _ErrorView(
                    message: '$error',
                    onRetry: controller.refresh,
                  ),
                  data: (page) => BrowseList(
                    novels: page.items,
                    hasMore: page.page.hasNext,
                    onEndReached: controller.loadMore,
                    onRefresh: controller.refresh,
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
