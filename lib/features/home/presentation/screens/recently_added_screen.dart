import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/home/domain/entities/home_feed.dart';
import 'package:novel_translator_mobile/features/home/presentation/providers/home_providers.dart';
import 'package:novel_translator_mobile/shared/router/app_routes.dart';
import 'package:novel_translator_mobile/shared/utils/network_image_url.dart';

class RecentlyAddedScreen extends ConsumerStatefulWidget {
  const RecentlyAddedScreen({super.key});

  @override
  ConsumerState<RecentlyAddedScreen> createState() =>
      _RecentlyAddedScreenState();
}

class _RecentlyAddedScreenState extends ConsumerState<RecentlyAddedScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      ref.read(recentlyAddedPaginatedProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recentlyAddedPaginatedProvider);

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            _Header(total: state.value?.total ?? 0),
            const Divider(height: 1, color: Color(0xFFE8E2CF)),
            Expanded(
              child: state.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.sage),
                ),
                error: (error, _) => _ErrorView(
                  message: '$error',
                  onRetry: () => ref
                      .read(recentlyAddedPaginatedProvider.notifier)
                      .refresh(),
                ),
                data: (page) {
                  if (page.items.isEmpty) {
                    return const Center(
                      child: Text(
                        'No novels yet.',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.sage,
                    onRefresh: () => ref
                        .read(recentlyAddedPaginatedProvider.notifier)
                        .refresh(),
                    child: GridView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 18,
                            mainAxisSpacing: 24,
                            childAspectRatio: 0.5,
                          ),
                      itemCount:
                          page.items.length + (page.isLoadingMore ? 3 : 0),
                      itemBuilder: (context, index) {
                        if (index >= page.items.length) {
                          return const _CardSkeleton();
                        }
                        return _NovelCard(
                          novel: page.items[index],
                          color: _colors[index % _colors.length],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 0.72,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(height: 12, width: 60, color: Colors.white54),
      ],
    );
  }
}

const _colors = [
  Color(0xFFF1D277),
  Color(0xFFB8C5EC),
  Color(0xFFBFE8EF),
  Color(0xFFA6DED3),
  Color(0xFF6FA98C),
  Color(0xFFF0B9B9),
];

class _Header extends StatelessWidget {
  const _Header({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        children: [
          _IconButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => context.pop(),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recently added',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$total titles crawled today',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: AppFontSizes.displaySubheading,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NovelCard extends StatelessWidget {
  const _NovelCard({required this.novel, required this.color});

  final RecentlyAddedNovel novel;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final imageUrl = resolveNetworkImageUrl(novel.novelCoverUrl);

    return InkWell(
      onTap: () => context.push(
        AppRoutes.novelDetailPath(novel.novelId),
        extra: NovelDetailArgs(language: novel.language),
      ),
      borderRadius: BorderRadius.circular(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 0.72,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                width: double.infinity,
                child: imageUrl == null
                    ? _CoverFallback(color: color)
                    : Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        headers: networkImageHeaders,
                        errorBuilder: (_, _, _) => _CoverFallback(color: color),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            novel.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: AppFontSizes.body,
              fontWeight: FontWeight.w900,
              height: 1.1,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            novel.novelSource,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: AppFontSizes.caption,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _CoverFallback extends StatelessWidget {
  const _CoverFallback({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color),
      child: Icon(
        Icons.auto_awesome,
        color: Colors.white.withValues(alpha: 0.34),
        size: 40,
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
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, color: AppColors.muted),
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
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 16, color: Colors.black87),
        ),
      ),
    );
  }
}
