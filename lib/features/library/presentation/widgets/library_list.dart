import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/core/permissions/app_capability.dart';
import 'package:novel_translator_mobile/core/permissions/permission_providers.dart';
import 'package:novel_translator_mobile/features/library/domain/entities/library_novel.dart';
import 'package:novel_translator_mobile/features/library/presentation/providers/library_controller.dart';
import 'package:novel_translator_mobile/features/library/presentation/providers/library_providers.dart';
import 'package:novel_translator_mobile/shared/app_messenger.dart';
import 'package:novel_translator_mobile/shared/router/app_routes.dart';
import 'package:novel_translator_mobile/shared/widgets/skeleton.dart';
import 'package:novel_translator_mobile/shared/widgets/translatable_text.dart';

const List<(Color, IconData)> _covers = [
  (Color(0xFFB9DCF0), Icons.auto_awesome),
  (AppColors.deepgreen, Icons.change_history_rounded),
  (AppColors.sage, Icons.brightness_1_outlined),
  (Color(0xFFE6B84B), Icons.bolt_rounded),
  (Color(0xFF8B7BC7), Icons.bubble_chart_outlined),
];

const double _coverHeight = 118;
const double _titleFontSize = 15;

String _short(String s, [int max = 14]) =>
    s.length > max ? '${s.substring(0, max)}...' : s;

String _compact(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return '$n';
}

class LibraryList extends StatefulWidget {
  const LibraryList({
    super.key,
    required this.novels,
    this.onEndReached,
    this.onRefresh,
    this.hasMore = false,
  });

  final List<LibraryNovel> novels;
  final VoidCallback? onEndReached;
  final Future<void> Function()? onRefresh;
  final bool hasMore;

  @override
  State<LibraryList> createState() => _LibraryListState();
}

class _LibraryListState extends State<LibraryList> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!widget.hasMore) return;
    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 320) {
      widget.onEndReached?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.novels.isEmpty) {
      return RefreshIndicator(
        onRefresh: widget.onRefresh ?? () async {},
        child: ListView(
          controller: _scroll,
          children: const [SizedBox(height: 120), _EmptyState()],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: widget.onRefresh ?? () async {},
      child: ListView.separated(
        controller: _scroll,
        padding: EdgeInsets.zero,
        itemCount: widget.novels.length + (widget.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          if (index >= widget.novels.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return _LibraryCard(novel: widget.novels[index]);
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_stories_outlined, size: 40, color: AppColors.muted),
          SizedBox(height: 12),
          Text('Nothing here yet', style: TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _LibraryCard extends ConsumerStatefulWidget {
  const _LibraryCard({required this.novel});

  final LibraryNovel novel;

  @override
  ConsumerState<_LibraryCard> createState() => _LibraryCardState();
}

class _LibraryCardState extends ConsumerState<_LibraryCard> {
  bool _savingFavorite = false;

  Future<void> _toggleFavorite() async {
    if (_savingFavorite) return;
    final permissions = ref.read(permissionPolicyProvider);
    if (!permissions.can(AppCapability.toggleFavourite)) return;

    setState(() => _savingFavorite = true);
    try {
      await ref
          .read(libraryControllerProvider.notifier)
          .toggleFavorite(widget.novel.novelId);
    } catch (_) {
      if (!mounted) return;
      showAppMessage(
        'Failed to update favorite',
        icon: Icons.error_outline_rounded,
        accentColor: const Color(0xFFE38B98),
      );
    } finally {
      if (mounted) setState(() => _savingFavorite = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final novel = widget.novel;
    final (coverColor, coverIcon) =
        _covers[novel.novelId.hashCode.abs() % _covers.length];
    final bool ongoing = novel.novelStatus.toLowerCase() == 'ongoing';
    final bool darkCover = coverColor.computeLuminance() < 0.5;
    final Color iconColor = (darkCover ? Colors.white : Colors.black)
        .withValues(alpha: 0.18);
    final canViewFavourite = ref
        .watch(permissionPolicyProvider)
        .can(AppCapability.viewFavourite);
    final double percent = novel.progressPercent;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        // Re-fetch on return so progress / status reflect anything changed
        // while reading. push() completes when the pushed route is popped.
        await context.push(
          AppRoutes.novelDetailPath(novel.novelId),
          extra: NovelDetailArgs(language: novel.language),
        );
        if (!context.mounted) return;
        ref.read(libraryControllerProvider.notifier).refresh();
        ref.invalidate(libraryStatusCountProvider);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CoverImage(
              imageUrl: novel.novelCoverUrl,
              coverColor: coverColor,
              coverIcon: coverIcon,
              iconColor: iconColor,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SizedBox(
                height: _coverHeight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Group 1 — title + author
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TranslatableText(
                                novel.title,
                                sourceLanguage: novel.language,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: _titleFontSize,
                                  height: 1.2,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            if (canViewFavourite) ...[
                              const SizedBox(width: 6),
                              IconButton(
                                style: IconButton.styleFrom(
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  minimumSize: Size.zero,
                                  padding: EdgeInsets.zero,
                                ),
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  novel.isFavourite
                                      ? Icons.favorite
                                      : Icons.favorite_border_rounded,
                                  size: 20,
                                  color: const Color(0xFFE38B98),
                                ),
                                onPressed: _savingFavorite
                                    ? null
                                    : () {
                                        _toggleFavorite();
                                      },
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_short(novel.authorName)}  ·  ${novel.novelSource}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: AppFontSizes.caption,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    // Group 2 — progress + status
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProgressRow(
                          currentEpisode: novel.currentChapter,
                          episodeCount: novel.episodeCount,
                          progress: novel.progress,
                          percent: percent,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _StatusLabel(ongoing: ongoing),
                            Text(
                              '${_compact(novel.characterCount)} chars',
                              style: const TextStyle(
                                fontSize: AppFontSizes.caption,
                                fontWeight: FontWeight.w600,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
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
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.currentEpisode,
    required this.episodeCount,
    required this.progress,
    required this.percent,
  });

  final int currentEpisode;
  final int episodeCount;
  final double progress;
  final double percent;

  @override
  Widget build(BuildContext context) {
    final hasStarted = currentEpisode > 0;

    return Row(
      children: [
        if (hasStarted) ...[
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Ch. $currentEpisode',
                  style: const TextStyle(
                    fontSize: AppFontSizes.body,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                TextSpan(
                  text: ' / $episodeCount',
                  style: const TextStyle(
                    fontSize: AppFontSizes.body,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(child: _ProgressBar(value: progress)),
        const SizedBox(width: 10),
        Text(
          '${percent.toStringAsFixed(1)}%',
          style: const TextStyle(
            fontSize: AppFontSizes.body,
            fontWeight: FontWeight.bold,
            color: AppColors.deepgreen,
          ),
        ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 6,
        color: const Color(0xFFE6E3D6),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value.clamp(0.0, 1.0),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.sage, Color(0xFF9AD2C4)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CoverSkeleton extends StatelessWidget {
  const _CoverSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Shimmer(
      child: SkeletonBox(width: 84, height: _coverHeight, radius: 12),
    );
  }
}

class _CoverImage extends StatelessWidget {
  const _CoverImage({
    required this.imageUrl,
    required this.coverColor,
    required this.coverIcon,
    required this.iconColor,
  });

  final String imageUrl;
  final Color coverColor;
  final IconData coverIcon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl.isNotEmpty;

    return Container(
      width: 84,
      height: _coverHeight,
      decoration: BoxDecoration(
        color: hasImage ? const Color(0xFFE3E0D4) : coverColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color.fromARGB(25, 0, 0, 0),
            blurRadius: 8,
            offset: Offset(6, 7),
          ),
        ],
      ),
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      child: hasImage
          ? Stack(
              fit: StackFit.expand,
              children: [
                const _CoverSkeleton(),
                Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  frameBuilder:
                      (context, child, frame, wasSynchronouslyLoaded) {
                        if (wasSynchronouslyLoaded || frame != null) {
                          return child;
                        }
                        return const SizedBox.shrink();
                      },
                  errorBuilder: (context, _, _) => Container(
                    color: coverColor,
                    alignment: Alignment.center,
                    child: Icon(coverIcon, size: 44, color: iconColor),
                  ),
                ),
              ],
            )
          : Icon(coverIcon, size: 44, color: iconColor),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.ongoing});

  final bool ongoing;

  @override
  Widget build(BuildContext context) {
    final Color color = ongoing ? AppColors.sage : const Color(0xFF8B7BC7);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            ongoing ? 'Ongoing' : 'Completed',
            style: TextStyle(
              fontSize: AppFontSizes.caption,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
