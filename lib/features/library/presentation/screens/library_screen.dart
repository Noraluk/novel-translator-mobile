import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/auth/presentation/providers/auth_controller.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_query.dart';
import 'package:novel_translator_mobile/features/library/presentation/providers/library_controller.dart';
import 'package:novel_translator_mobile/features/library/presentation/widgets/library_filter_chips.dart';
import 'package:novel_translator_mobile/features/library/presentation/widgets/library_list.dart';
import 'package:novel_translator_mobile/features/library/presentation/widgets/library_list_skeleton.dart';
import 'package:novel_translator_mobile/features/library/presentation/widgets/library_search.dart';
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

const Map<LibraryStatus, String> _statusSubtitles = {
  LibraryStatus.reading: "Titles you've started but haven't finished",
  LibraryStatus.favourite: "Titles you've marked as favourites",
  LibraryStatus.completed: "Titles you've finished reading",
};

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(libraryControllerProvider.notifier).search(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);

    if (auth.isLoading) {
      return const AppScreen(
        padding: EdgeInsets.zero,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (!auth.hasValue || auth.value == null) {
      return const AppScreen(
        padding: EdgeInsets.zero,
        child: _LibraryLoginRequired(),
      );
    }

    final state = ref.watch(libraryControllerProvider);
    final controller = ref.read(libraryControllerProvider.notifier);
    final status = controller.query.status;

    final totalTitles = state.maybeWhen(
      data: (page) => page.page.total,
      orElse: () => 0,
    );
    final loadedSources = state.maybeWhen(
      data: (page) => page.items.map((n) => n.novelSource).toSet().length,
      orElse: () => 0,
    );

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
                _LibraryHeader(
                  totalTitles: totalTitles,
                  sourceCount: loadedSources,
                ),
                const SizedBox(height: 16),
                LibrarySearch(onChanged: _onSearchChanged),
                const SizedBox(height: 16),
                LibraryFilterChips(
                  selected: status,
                  onSelected: controller.setStatus,
                ),
                const SizedBox(height: 12),
                Text(
                  _statusSubtitles[status] ?? '',
                  style: const TextStyle(
                    fontSize: AppFontSizes.caption,
                    color: AppColors.muted,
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
                  loading: () => const LibraryListSkeleton(),
                  error: (error, _) => _ErrorView(
                    message: '$error',
                    onRetry: controller.refresh,
                  ),
                  data: (page) => LibraryList(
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

class _LibraryLoginRequired extends StatelessWidget {
  const _LibraryLoginRequired();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        22,
        18,
        22,
        AppBottomNav.clearance + 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Library',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2E3A2F),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your saved novels and reading progress live here.',
            style: TextStyle(
              fontSize: AppFontSizes.caption,
              color: AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 108,
                    height: 108,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.58),
                      border: Border.all(color: const Color(0xFFE5DDC8)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 22,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      size: 42,
                      color: AppColors.deepgreen,
                    ),
                  ),
                  const SizedBox(height: 26),
                  const Text(
                    'Sign in to use your library',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2E3A2F),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Library is available for signed-in readers so your follows, favorites, and progress can sync across devices. Sign in from the Profile tab when you are ready.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.45,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}

class _LibraryHeader extends StatelessWidget {
  const _LibraryHeader({required this.totalTitles, required this.sourceCount});

  final int totalTitles;
  final int sourceCount;

  @override
  Widget build(BuildContext context) {
    final parts = <String>[
      '${_formatCount(totalTitles)} ${totalTitles == 1 ? 'TITLE' : 'TITLES'}',
      if (sourceCount > 0)
        '$sourceCount ${sourceCount == 1 ? 'SOURCE' : 'SOURCES'}',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          parts.join('  ·  '),
          style: const TextStyle(
            fontSize: AppFontSizes.eyebrow,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'My Library',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: Color(0xFF2E3A2F),
          ),
        ),
      ],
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
