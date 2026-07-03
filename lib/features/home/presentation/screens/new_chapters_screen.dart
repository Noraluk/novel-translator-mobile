import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_font_sizes.dart';
import 'package:novel_translator_mobile/features/home/domain/entities/home_feed.dart';
import 'package:novel_translator_mobile/features/home/presentation/providers/home_providers.dart';
import 'package:novel_translator_mobile/features/home/presentation/utils/home_time_format.dart';
import 'package:novel_translator_mobile/shared/router/app_routes.dart';
import 'package:novel_translator_mobile/shared/utils/network_image_url.dart';

class NewChaptersScreen extends ConsumerWidget {
  const NewChaptersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(newChaptersArchiveProvider);

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            state.maybeWhen(
              data: (archive) => _Header(
                total:
                    archive.today.totalNewChapters +
                    archive.yesterday.totalNewChapters,
              ),
              orElse: () => const _Header(total: 0),
            ),
            const Divider(height: 1, color: Color(0xFFE8E2CF)),
            Expanded(
              child: state.when(
                loading: () => const _LoadingList(),
                error: (error, _) => _ErrorView(
                  message: '$error',
                  onRetry: () => ref.invalidate(newChaptersArchiveProvider),
                ),
                data: (archive) => RefreshIndicator(
                  color: AppColors.sage,
                  onRefresh: () async =>
                      ref.refresh(newChaptersArchiveProvider.future),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 40),
                    children: [
                      _Section(
                        title: 'TODAY',
                        items: archive.today.items,
                        colorOffset: 0,
                        emptyMessage: "You're all caught up today.",
                      ),
                      const SizedBox(height: 15),
                      _Section(
                        title: 'YESTERDAY',
                        items: archive.yesterday.items,
                        colorOffset: 4,
                        emptyMessage: 'No chapter updates yesterday.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
                  'New chapters',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$total updates from novels you follow',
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

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.items,
    required this.colorOffset,
    required this.emptyMessage,
  });

  final String title;
  final List<NewChapterNovel> items;
  final int colorOffset;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 14,
            fontWeight: FontWeight.w900,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          _EmptySection(message: emptyMessage)
        else
          for (var i = 0; i < items.length; i++) ...[
            _NovelCard(
              item: items[i],
              color: _colors[(i + colorOffset) % _colors.length],
            ),
            if (i != items.length - 1) const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _NovelCard extends StatefulWidget {
  const _NovelCard({required this.item, required this.color});

  final NewChapterNovel item;
  final Color color;

  @override
  State<_NovelCard> createState() => _NovelCardState();
}

class _NovelCardState extends State<_NovelCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final chapters = item.chapters.isEmpty
        ? [item.latestChapter]
        : item.chapters;
    final count = chapters.length;
    final timeAgo = formatDateTime(item.latestChapter.detectedAt);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8E2CF)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                children: [
                  _Cover(url: item.novelCoverUrl, color: widget.color),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.novelTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontFamily: 'serif',
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            height: 1.05,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$count new ${count == 1 ? 'chapter' : 'chapters'}  ·  ${_sourceLabel(item.source)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.sage,
                            fontSize: AppFontSizes.body,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          timeAgo,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: AppFontSizes.subText,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1, color: Color(0xFFE8E2CF)),
            for (final chapter in chapters)
              _ChapterRow(novelId: item.novelId, chapter: chapter),
          ],
        ],
      ),
    );
  }
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({required this.novelId, required this.chapter});

  final String novelId;
  final LatestChapter chapter;

  @override
  Widget build(BuildContext context) {
    final label = chapter.chapterLabel.isEmpty
        ? 'Ch. ${chapter.chapterNumber}'
        : chapter.chapterLabel;
    final title = chapter.chapterTitle.trim();

    return InkWell(
      onTap: () => context.push(
        AppRoutes.novelDetailPath(novelId),
        extra: const NovelDetailArgs(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.sage,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: AppFontSizes.body,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (title.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: AppFontSizes.caption,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatDateTime(chapter.detectedAt),
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: AppFontSizes.subText,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.url, required this.color});

  final String url;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final imageUrl = resolveNetworkImageUrl(url);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 60,
        height: 70,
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
        size: 34,
      ),
    );
  }
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8E2CF)),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: AppFontSizes.body,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 40),
      children: [
        for (var section = 0; section < 2; section++) ...[
          Container(width: 90, height: 16, color: Colors.white54),
          const SizedBox(height: 16),
          for (var i = 0; i < 3; i++) ...[
            Container(
              height: 104,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(22),
              ),
            ),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 14),
        ],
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

const _colors = [
  Color(0xFFF0B9B9),
  Color(0xFFA9E1D4),
  AppColors.sage,
  Color(0xFFF1D277),
  Color(0xFFB8C5EC),
  Color(0xFFBFE8EF),
];

String _sourceLabel(String source) {
  final trimmed = source.trim();
  if (trimmed.isEmpty) return 'Source';
  return trimmed
      .split(RegExp(r'[_\-\s]+'))
      .where((part) => part.isNotEmpty)
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}
