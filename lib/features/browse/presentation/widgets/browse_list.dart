import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/core/permissions/app_capability.dart';
import 'package:novel_translator_mobile/core/permissions/permission_providers.dart';
import 'package:novel_translator_mobile/features/browse/providers/browse_controller.dart';
import 'package:novel_translator_mobile/features/novel/domain/entities/novel.dart';
import 'package:novel_translator_mobile/shared/app_messenger.dart';
import 'package:novel_translator_mobile/shared/router/app_routes.dart';
import 'package:novel_translator_mobile/shared/widgets/skeleton.dart';
import 'package:novel_translator_mobile/shared/widgets/translatable_text.dart';
import 'package:novel_translator_mobile/shared/widgets/translated_summary_dialog.dart';

const List<(Color, IconData)> _covers = [
  (Color(0xFFB9DCF0), Icons.auto_awesome),
  (AppColors.deepgreen, Icons.change_history_rounded),
  (AppColors.sage, Icons.brightness_1_outlined),
  (Color(0xFFE6B84B), Icons.bolt_rounded),
  (Color(0xFF8B7BC7), Icons.bubble_chart_outlined),
];

String _short(String s, [int max = 5]) =>
    s.length > max ? '${s.substring(0, max)}...' : s;

const double _titleFontSize = 14;
const double _titleHeightFactor = 1.3;
const TextStyle _titleStyle = TextStyle(
  fontSize: _titleFontSize,
  height: _titleHeightFactor,
  fontWeight: FontWeight.bold,
  color: Colors.black87,
);
const double _titleMaxHeight = _titleFontSize * _titleHeightFactor * 2;

const double _cardContentHeight = 156;

String _compact(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
  return '$n';
}

/// Compact "updated X ago" from `Novel.lastUpdatedAt`.
String _updatedAgo(String lastUpdatedAt) {
  final updatedAt = _parseLastUpdatedAt(lastUpdatedAt);
  if (updatedAt == null) return '';

  final now = DateTime.now();
  final d = now.isBefore(updatedAt) ? Duration.zero : now.difference(updatedAt);
  final String when;
  if (d.inDays >= 365) {
    when = '${(d.inDays / 365).floor()}y';
  } else if (d.inDays >= 30) {
    when = '${(d.inDays / 30).floor()}mo';
  } else if (d.inDays >= 1) {
    final hours = d.inHours.remainder(24);
    when = hours > 0 ? '${d.inDays}d ${hours}h' : '${d.inDays}d';
  } else if (d.inHours >= 1) {
    when = '${d.inHours}h';
  } else if (d.inMinutes >= 1) {
    when = '${d.inMinutes}m';
  } else {
    when = 'now';
  }
  return when;
}

DateTime? _parseLastUpdatedAt(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  return DateTime.tryParse(trimmed);
}

class BrowseList extends StatefulWidget {
  const BrowseList({
    super.key,
    required this.novels,
    this.onEndReached,
    this.onRefresh,
    this.hasMore = false,
  });

  final List<Novel> novels;
  final VoidCallback? onEndReached;
  final Future<void> Function()? onRefresh;
  final bool hasMore;

  @override
  State<BrowseList> createState() => _BrowseListState();
}

class _BrowseListState extends State<BrowseList> {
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
        color: AppColors.deepgreen,
        child: ListView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 160),
            Center(
              child: Text(
                'No novels found',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: widget.onRefresh ?? () async {},
      color: AppColors.deepgreen,
      child: ListView.separated(
        controller: _scroll,
        padding: EdgeInsets.zero,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: widget.novels.length + (widget.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          if (index >= widget.novels.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return _BrowseCard(novel: widget.novels[index]);
        },
      ),
    );
  }
}

class _BrowseCard extends ConsumerStatefulWidget {
  const _BrowseCard({required this.novel});

  final Novel novel;

  @override
  ConsumerState<_BrowseCard> createState() => _BrowseCardState();
}

class _BrowseCardState extends ConsumerState<_BrowseCard> {
  bool _savingFavorite = false;

  Future<void> _toggleFavorite() async {
    if (_savingFavorite) return;
    final permissions = ref.read(permissionPolicyProvider);
    if (!permissions.can(AppCapability.toggleFavourite)) return;

    setState(() => _savingFavorite = true);
    try {
      await ref
          .read(browseControllerProvider.notifier)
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
    final updated = _updatedAgo(novel.lastUpdatedAt);
    final canViewFavourite = ref
        .watch(permissionPolicyProvider)
        .can(AppCapability.viewFavourite);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusScope.of(context).unfocus();
        context.push(
          AppRoutes.novelDetailPath(novel.novelId),
          extra: NovelDetailArgs(language: novel.language),
        );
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
            Stack(
              children: [
                _CoverImage(
                  imageUrl: novel.novelCoverUrl,
                  coverColor: coverColor,
                  coverIcon: coverIcon,
                  iconColor: iconColor,
                ),
                if (updated.isNotEmpty)
                  Positioned(
                    left: 4,
                    right: 4,
                    bottom: 6,
                    child: _UpdatedPill(label: updated),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SizedBox(
                height: _cardContentHeight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxHeight: _titleMaxHeight,
                                ),
                                child: SingleChildScrollView(
                                  child: TranslatableText(
                                    novel.novelTitle,
                                    sourceLanguage: novel.language,
                                    style: _titleStyle,
                                  ),
                                ),
                              ),
                            ),
                            if (canViewFavourite) ...[
                              const SizedBox(width: 8),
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
                        const SizedBox(height: 4),
                        Text(
                          '${_short(novel.novelAuthor)}  ·  ${novel.novelSource}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: AppFontSizes.caption,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _GenreChip(label: novel.genre),
                            const SizedBox(width: 6),
                            Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (final tag in novel.tags) ...[
                                      _TagChip(
                                        label: tag,
                                        sourceLanguage: novel.language,
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (novel.summary.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => showTranslatedSummary(
                              context,
                              text: novel.summary,
                              sourceLanguage: novel.language,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: TranslatableText(
                                novel.summary,
                                sourceLanguage: novel.language,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: AppFontSizes.caption,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _StatusLabel(ongoing: ongoing),
                        Row(
                          children: [
                            Text(
                              '${_compact(novel.knownChapterCount)} ch',
                              style: const TextStyle(
                                fontSize: AppFontSizes.caption,
                                color: AppColors.muted,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: Text(
                                '|',
                                style: const TextStyle(
                                  fontSize: AppFontSizes.caption,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                            Text(
                              '${_compact(novel.characterCount)} chars',
                              style: const TextStyle(
                                fontSize: AppFontSizes.caption,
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

class _CoverSkeleton extends StatelessWidget {
  const _CoverSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Shimmer(
      child: SkeletonBox(width: 84, height: _cardContentHeight, radius: 12),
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
      height: _cardContentHeight,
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
                    child: Icon(coverIcon, size: 48, color: iconColor),
                  ),
                ),
              ],
            )
          : Icon(coverIcon, size: 48, color: iconColor),
    );
  }
}

class _UpdatedPill extends StatelessWidget {
  const _UpdatedPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.schedule_rounded, size: 10, color: Colors.white),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, this.sourceLanguage});

  final String label;
  final String? sourceLanguage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.sage.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: TranslatableText(
        label,
        sourceLanguage: sourceLanguage,
        style: const TextStyle(
          fontSize: AppFontSizes.subText,
          fontWeight: FontWeight.w600,
          color: AppColors.deepgreen,
        ),
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  const _GenreChip({required this.label});

  final String label;

  static const Color _orange = Color(0xFFE07B2E);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _orange.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: AppFontSizes.subText,
          fontWeight: FontWeight.w600,
          color: _orange,
        ),
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.ongoing});

  final bool ongoing;

  @override
  Widget build(BuildContext context) {
    final Color color = ongoing ? AppColors.sage : const Color(0xFF8B7BC7);
    return Row(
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
    );
  }
}
