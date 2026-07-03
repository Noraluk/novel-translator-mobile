import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/core/permissions/app_capability.dart';
import 'package:novel_translator_mobile/core/permissions/permission_providers.dart';
import 'package:novel_translator_mobile/features/home/domain/entities/home_feed.dart';
import 'package:novel_translator_mobile/features/home/presentation/providers/home_providers.dart';
import 'package:novel_translator_mobile/shared/router/app_routes.dart';
import 'package:novel_translator_mobile/shared/utils/network_image_url.dart';

class ContinueReading extends ConsumerWidget {
  const ContinueReading({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissions = ref.watch(permissionPolicyProvider);
    if (!permissions.can(AppCapability.viewContinueReading)) {
      return const SizedBox.shrink();
    }

    final state = ref.watch(continueReadingProvider);
    return state.when(
      loading: () => const _ContinueSkeleton(),
      error: (_, _) => const SizedBox.shrink(),
      data: (item) =>
          item == null ? const _EmptyContinueCard() : _ProgressCard(item: item),
    );
  }
}

class _EmptyContinueCard extends StatelessWidget {
  const _EmptyContinueCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF6FB68B), Color(0xFF9DD6B3)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.sage.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CONTINUE READING',
            style: TextStyle(
              color: Colors.white,
              fontSize: AppFontSizes.subText,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.2,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Nothing on the go yet',
            style: TextStyle(
              color: Colors.white,
              fontFamily: 'serif',
              fontSize: 25,
              fontWeight: FontWeight.w900,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Open any novel and it'll wait for you right here.",
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: AppFontSizes.displaySubheading,
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 26),
          SizedBox(
            height: 44,
            child: FilledButton.icon(
              onPressed: () => context.go(AppRoutes.browse),
              icon: const Icon(Icons.explore_outlined, size: 20),
              label: const Text(
                'Browse novels',
                style: TextStyle(
                  fontSize: AppFontSizes.displaySubheading,
                  fontWeight: FontWeight.w900,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.sage,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.item});

  final ContinueReadingItem item;

  @override
  Widget build(BuildContext context) {
    final progress = ((item.readingProgressPercent ?? 0) / 100).clamp(0.0, 1.0);

    return InkWell(
      onTap: () => _openReader(context),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF6FB68B), Color(0xFF9DD6B3)],
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: AppColors.sage.withValues(alpha: 0.22),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            _Cover(url: item.novelCoverUrl),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 124,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'CONTINUE READING',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: AppFontSizes.subText,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.novelTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'serif',
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        height: 1.12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.continueChapterLabel.isEmpty
                          ? item.continueEpisodeName
                          : item.continueChapterLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: AppFontSizes.body,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              minHeight: 7,
                              value: progress,
                              color: const Color(0xFFD7F0F7),
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.24,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        SizedBox(
                          height: 34,
                          child: FilledButton(
                            onPressed: () => _openReader(context),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.sage,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                              shape: const StadiumBorder(),
                            ),
                            child: const Text(
                              'Resume',
                              style: TextStyle(
                                fontSize: AppFontSizes.body,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openReader(BuildContext context) {
    final total = ((item.nextEpisodeIndex ?? item.continueEpisodeIndex) + 1)
        .clamp(1, 999999);
    context.pushNamed(
      AppRoutes.readerName,
      pathParameters: {
        'id': item.novelId,
        'episode': '${item.continueEpisodeIndex}',
      },
      extra: ReaderArgs(
        totalChapters: total,
        initialParagraphIndex: item.paragraphIndex,
        initialScrollRatio: item.scrollRatio,
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final imageUrl = resolveNetworkImageUrl(url);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 92,
        height: 124,
        child: imageUrl == null
            ? const _CoverFallback(color: Color(0xFFA3D3B5))
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                headers: networkImageHeaders,
                errorBuilder: (_, _, _) =>
                    const _CoverFallback(color: Color(0xFFA3D3B5)),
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
        Icons.auto_stories_outlined,
        size: 42,
        color: Colors.white.withValues(alpha: 0.34),
      ),
    );
  }
}

class _ContinueSkeleton extends StatelessWidget {
  const _ContinueSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 152,
      decoration: BoxDecoration(
        color: AppColors.sage.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(22),
      ),
    );
  }
}
