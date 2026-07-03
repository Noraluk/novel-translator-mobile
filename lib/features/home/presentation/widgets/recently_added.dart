import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/home/domain/entities/home_feed.dart';
import 'package:novel_translator_mobile/features/home/presentation/providers/home_providers.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/home_empty_state.dart';
import 'package:novel_translator_mobile/shared/router/app_routes.dart';
import 'package:novel_translator_mobile/shared/utils/network_image_url.dart';

class RecentlyAdded extends ConsumerWidget {
  const RecentlyAdded({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recentlyAddedProvider);
    return state.when(
      loading: () => const _RecentlyAddedSkeleton(),
      error: (_, _) => const SizedBox.shrink(),
      data: (feed) {
        final hasItems = feed.items.isNotEmpty;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RecentlyAddedHeader(
              subtitle: hasItems
                  ? 'Synced ${_timeAgo(feed.items.first.crawledAt)} · ${feed.totalCrawledNovels} novels'
                  : 'Syncing sources...',
              dotColor: hasItems ? AppColors.sage : const Color(0xFFE7C95B),
            ),
            const SizedBox(height: 14),
            if (!hasItems)
              const HomeEmptyState(
                icon: Icons.search_rounded,
                title: 'No novels yet',
                message:
                    'Add a source or search for a title to start your collection.',
              )
            else
              SizedBox(
                height: 150,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  padding: EdgeInsets.zero,
                  itemCount: feed.items.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 16),
                  itemBuilder: (context, index) => _RecentlyAddedCard(
                    novel: feed.items[index],
                    color: _colors[index % _colors.length],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

const _colors = [
  Color(0xFFF1D277),
  Color(0xFFB8C5EC),
  Color(0xFFBFE8EF),
  Color(0xFFA6DED3),
];

class _RecentlyAddedHeader extends StatelessWidget {
  const _RecentlyAddedHeader({required this.subtitle, required this.dotColor});

  final String subtitle;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recently added',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: AppFontSizes.displayHome,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: AppFontSizes.body,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: () => context.push(AppRoutes.recentlyAdded),
          borderRadius: BorderRadius.circular(8),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              children: [
                Text(
                  'See all',
                  style: TextStyle(
                    color: AppColors.sage,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.sage,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RecentlyAddedCard extends StatelessWidget {
  const _RecentlyAddedCard({required this.novel, required this.color});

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
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 86,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: 86,
                height: 116,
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
            const SizedBox(height: 8),
            Text(
              novel.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'serif',
                fontSize: AppFontSizes.body,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
              ),
            ),
          ],
        ),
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
        size: 48,
      ),
    );
  }
}

class _RecentlyAddedSkeleton extends StatelessWidget {
  const _RecentlyAddedSkeleton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (_, _) => Container(
          width: 86,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

String _timeAgo(String value) {
  final date = DateTime.tryParse(value);
  if (date == null) return 'today';
  final diff = DateTime.now().difference(date.toLocal());
  if (diff.inMinutes < 1) return 'now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${diff.inHours} hr ago';
  return '${diff.inDays} d ago';
}
