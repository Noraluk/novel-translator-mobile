import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/home/domain/entities/home_feed.dart';
import 'package:novel_translator_mobile/features/home/presentation/providers/home_providers.dart';
import 'package:novel_translator_mobile/features/home/presentation/utils/home_time_format.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/home_empty_state.dart';
import 'package:novel_translator_mobile/features/home/presentation/widgets/section_header.dart';
import 'package:novel_translator_mobile/shared/router/app_routes.dart';
import 'package:novel_translator_mobile/shared/utils/network_image_url.dart';

class NewChapter extends ConsumerWidget {
  const NewChapter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(newChaptersProvider);
    return state.when(
      loading: () => const _NewChapterSkeleton(),
      error: (_, _) => const SizedBox.shrink(),
      data: (feed) {
        final items = feed.items.take(3).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'New chapters',
              subtitle: 'From novels you follow',
              onSeeAll: () => context.push(AppRoutes.newChapters),
            ),
            const SizedBox(height: 10),
            if (items.isEmpty)
              const HomeEmptyState(
                icon: Icons.check_rounded,
                title: "You're all caught up",
                message:
                    'New chapters from novels you follow will show up here.',
              )
            else
              for (var i = 0; i < items.length; i++) ...[
                _NewChapterCard(
                  item: items[i],
                  color: _colors[i % _colors.length],
                ),
                if (i != items.length - 1) const SizedBox(height: 8),
              ],
          ],
        );
      },
    );
  }
}

const _colors = [Color(0xFFF0B9B9), Color(0xFFA9E1D4), AppColors.sage];

class _NewChapterCard extends StatelessWidget {
  const _NewChapterCard({required this.item, required this.color});

  final NewChapterNovel item;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final chapter = item.latestChapter.chapterLabel.isEmpty
        ? 'Ch. ${item.latestChapter.chapterNumber}'
        : item.latestChapter.chapterLabel;
    final timeAgo = formatDateTime(item.latestChapter.detectedAt);

    return InkWell(
      onTap: () => context.push(
        AppRoutes.novelDetailPath(item.novelId),
        extra: const NovelDetailArgs(),
      ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE8E2CF)),
        ),
        child: Row(
          children: [
            _SmallCover(url: item.novelCoverUrl, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.novelTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontSize: 15.5,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          chapter,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.sage,
                            fontSize: AppFontSizes.body,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const Text(
                        '  ·  ',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: AppFontSizes.caption,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          timeAgo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: AppFontSizes.caption,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallCover extends StatelessWidget {
  const _SmallCover({required this.url, required this.color});

  final String url;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final imageUrl = resolveNetworkImageUrl(url);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 48,
        height: 56,
        child: imageUrl == null
            ? _CoverFallback(color: color)
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                headers: networkImageHeaders,
                errorBuilder: (_, _, _) => _CoverFallback(color: color),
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
        size: 26,
      ),
    );
  }
}

class _NewChapterSkeleton extends StatelessWidget {
  const _NewChapterSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 3; i++) ...[
          Container(
            height: 76,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE8E2CF)),
            ),
          ),
          if (i != 2) const SizedBox(height: 8),
        ],
      ],
    );
  }
}
